#!/bin/sh
set -eu
# Installed BSA product assembly. Generic CLI behavior belongs to SwiftAgent.
bsa=${1:?usage: cli-smoke.sh /absolute/path/to/bsa}
source_directory=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
version=$(sed -n 's/.*"version"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' "$source_directory/Sources/bsa/agent.json")
fixture=$(mktemp -d)
trap 'rm -rf "$fixture"' EXIT HUP INT TERM
export XDG_DATA_HOME="$fixture/data"
export XDG_CONFIG_HOME="$fixture/config"
export BSA_TEST_PROMPT="$fixture/prompt"
mkdir -p "$fixture/bin" "$fixture/project" "$XDG_CONFIG_HOME/bsa"
cat > "$fixture/bin/product-harness" <<'HARNESS'
#!/bin/sh
printf '%s\n' "$1" > "$BSA_TEST_PROMPT"
printf 'after\n' > value.txt
printf 'Correct the product fixture\n'
HARNESS
chmod +x "$fixture/bin/product-harness"
export PATH="$fixture/bin:$PATH"
cd "$fixture/project"
"$bsa" --version > "$fixture/version"
grep -Eq "^Boy Scout Agent $version( \([^()]+\))?$" "$fixture/version"

"$bsa" --help > "$fixture/help"
grep -q 'Usage: bsa ' "$fixture/help"
grep -q 'small, verified codebase improvements' "$fixture/help"
grep -q 'bsa run --harness codex --reviewer agy --format jsonl' "$fixture/help"
grep -q 'bsa mission' "$fixture/help"
grep -q 'Command options: bsa <command> --help (e.g. bsa run --help)' "$fixture/help"
# Top-level aliases use BSA's overview, while command help retains shared options.
if grep -q 'Mission & iterations:' "$fixture/help"; then exit 1; fi
"$bsa" > "$fixture/no-arguments-help"
cmp "$fixture/help" "$fixture/no-arguments-help"
for alias in -h help; do
    "$bsa" "$alias" > "$fixture/alias-help"
    cmp "$fixture/help" "$fixture/alias-help"
done
"$bsa" mission list > "$fixture/missions"
grep -q documentation "$fixture/missions"
"$bsa" mission documentation > "$fixture/documentation-mission"
[ -s "$fixture/documentation-mission" ]
grep -q 'https://github.com/tadija/boy-scout-agent/blob/main/Docs/Configuration.md' "$fixture/help"
"$bsa" run --help > "$fixture/full-help"
grep -q -- '--action ACTION' "$fixture/full-help"
grep -q -- '--reviewer NAME' "$fixture/full-help"
grep -q -- '--format FORMAT' "$fixture/full-help"
grep -q -- '--mode MODE' "$fixture/full-help"
grep -q -- '--tasks' "$fixture/full-help"
grep -q -- '--completion TEXT' "$fixture/full-help"
grep -q -- '--stream' "$fixture/full-help"
grep -q -- '--anthropic-model NAME' "$fixture/full-help"
grep -q -- '--gemini-model NAME' "$fixture/full-help"
grep -q -- '--flow NAME|PATH' "$fixture/full-help"
grep -q -- '--stage NAME' "$fixture/full-help"
grep -q -- '--resume' "$fixture/full-help"
grep -q -- '--trust-workspace' "$fixture/full-help"
grep -q -- '--no-workspace-config' "$fixture/full-help"
"$bsa" flow list > "$fixture/flows"
grep -q audit "$fixture/flows"
"$bsa" squash --help > "$fixture/squash-help"
grep -q 'Usage: bsa squash' "$fixture/squash-help"
grep -q -- '--identity VALUE' "$fixture/squash-help"
grep -q -- '--harness NAME' "$fixture/squash-help"
if grep -q -- '--ai' "$fixture/squash-help"; then exit 1; fi
if grep -q -- '--no-ai' "$fixture/squash-help"; then exit 1; fi
"$bsa" completion zsh > "$fixture/completion-zsh"
grep -q '^#compdef bsa$' "$fixture/completion-zsh"
# Specialized products must never generate developer projects.
if "$bsa" init unwanted-agent > "$fixture/scaffold" 2>&1; then exit 1; fi
[ ! -e unwanted-agent ]
"$bsa" init > "$fixture/init"
[ -f bsa.json ]
grep -q '"identity" : "Boy Scout Agent <boy-scout-agent@localhost>"' bsa.json
grep -q '"includeHarness" : true' bsa.json
grep -q '"branch" : null' bsa.json
grep -q '"delivery" : "git"' bsa.json
grep -q '"action" : "commit"' bsa.json
grep -q '"mode" : "standard"' bsa.json
# Verify discovery of the product configuration namespace.
printf '%s\n' '{"instructions":"BSA_GLOBAL_GUIDANCE"}' > "$XDG_CONFIG_HOME/bsa/config.json"
printf '%s\n' '{"executor":"product-harness","tools":{"product-harness":["product-harness","{prompt}"]},"verification":["test -s value.txt"]}' > bsa.json
git init -q -b main
git config user.name 'BSA Test'
git config user.email bsa@example.invalid
printf 'before\n' > value.txt
git add .
git commit -qm Initial
"$bsa" config --prompt > "$fixture/preview"
grep -q '^# Boy Scout Agent' "$fixture/preview"
grep -q 'Leave the codebase a little better' "$fixture/preview"
grep -q BSA_GLOBAL_GUIDANCE "$fixture/preview"
"$bsa" run > "$fixture/run"
grep -q 'Commit: bsa (' "$fixture/run"
"$bsa" logs --tail 5 > "$fixture/logs"
grep -q 'Correct the product fixture' "$fixture/logs"
grep -q '^# Boy Scout Agent' "$BSA_TEST_PROMPT"
grep -q 'Leave the codebase a little better' "$BSA_TEST_PROMPT"
[ "$(git show -s --format='%an <%ae>|%s' bsa)" = 'Boy Scout Agent <boy-scout-agent@localhost>|bsa: Correct the product fixture [product-harness]' ]
[ -d "$XDG_DATA_HOME/bsa/repositories" ]
[ "$(git rev-parse --abbrev-ref HEAD)" = main ]

"$bsa" clean --dry-run > "$fixture/clean"
grep -q 'Workspace state is clean' "$fixture/clean"

"$bsa" status > "$fixture/status"
grep -q 'Delivery: git. Mode: standard. Git action: commit' "$fixture/status"
grep -q 'Completed 1 iteration(s): 1 change(s), 0 failure(s).' "$fixture/run"

# Runtime Git settings and mission replacement work in the standalone product.
printf '%s\n' '{"git":{"identity":"Boy Scout Agent <boy-scout-agent@localhost>","branch":"configured-improvements"},"executor":"product-harness","tools":{"product-harness":["product-harness","{prompt}"]},"verification":["test -s value.txt"]}' > bsa.json
"$bsa" config > "$fixture/configured"
grep -q '"branch" : "configured-improvements"' "$fixture/configured"
printf 'BSA_RUNTIME_MISSION\n' > "$fixture/override.md"
"$bsa" run --mission "$fixture/override.md" --action commit --branch custom-improvements > "$fixture/override-run"
grep -q BSA_RUNTIME_MISSION "$BSA_TEST_PROMPT"
grep -q 'Commit: custom-improvements (' "$fixture/override-run"
if grep -q '^# Boy Scout Agent' "$BSA_TEST_PROMPT"; then exit 1; fi

# Missing verification warns without blocking the first run.
printf '%s\n' '{"executor":"product-harness","tools":{"product-harness":["product-harness","{prompt}"]}}' > bsa.json
"$bsa" run --branch without-verification > "$fixture/without-verification" 2> "$fixture/without-verification-stderr"
grep -q 'Commit: without-verification (' "$fixture/without-verification"
grep -q 'Warning: No verification configured' "$fixture/without-verification-stderr"
"$bsa" doctor > "$fixture/doctor" 2> "$fixture/doctor-stderr"
grep -q 'Warning: No verification configured' "$fixture/doctor-stderr"
printf '%s\n' '{"executor":"product-harness","tools":{"product-harness":["product-harness","{prompt}"]},"verification":[]}' > bsa.json
"$bsa" doctor > "$fixture/doctor-skipped" 2> "$fixture/doctor-skipped-stderr"
if grep -q 'No verification configured' "$fixture/doctor-skipped-stderr"; then exit 1; fi

# Deterministic squash with --identity git and -C workspace targeting.
"$bsa" -C "$fixture/project" squash --branch custom-improvements --into main --identity git > "$fixture/squash-run"
grep -q 'Squashed custom-improvements into main' "$fixture/squash-run"
[ "$(git show -s --format='%an <%ae>|%cn <%ce>' main)" = 'BSA Test <bsa@example.invalid>|BSA Test <bsa@example.invalid>' ]

printf 'BSA product CLI smoke test passed\n'
