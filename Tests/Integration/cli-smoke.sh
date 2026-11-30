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
# Specialized products must never generate developer projects.
if "$bsa" init unwanted-agent > "$fixture/scaffold" 2>&1; then exit 1; fi
[ ! -e unwanted-agent ]
"$bsa" init > "$fixture/init"
[ -f bsa.json ]
grep -q 'Boy Scout Agent <boy-scout-agent@localhost>' bsa.json
grep -q '"mode" : "git"' bsa.json
grep -q '"gitAction" : "commit"' bsa.json
grep -q '"layout" : "standard"' bsa.json
# Verify discovery of the product configuration namespace.
printf '%s\n' '{"instructions":"BSA_GLOBAL_GUIDANCE"}' > "$XDG_CONFIG_HOME/bsa/config.json"
printf '%s\n' '{"branch":"configured-improvements","harness":"custom","customCommand":["product-harness","{prompt}"],"verification":["test -s value.txt"]}' > bsa.json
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
"$bsa" doctor > "$fixture/doctor"
grep -q 'mission OK' "$fixture/doctor"
"$bsa" run --mode git --git-action commit --branch selected-improvements > "$fixture/run"
grep -q 'committed on selected-improvements' "$fixture/run"
grep -q '^# Boy Scout Agent' "$BSA_TEST_PROMPT"
grep -q 'Leave the codebase a little better' "$BSA_TEST_PROMPT"
[ "$(git show -s --format='%an <%ae>|%s' selected-improvements)" = 'Boy Scout Agent <boy-scout-agent@localhost>|bsa: Correct the product fixture' ]
[ -d "$XDG_DATA_HOME/bsa/repositories" ]
# CLI branch selection overrides the configured destination.
if git show-ref --verify --quiet refs/heads/configured-improvements; then exit 1; fi

"$bsa" status > "$fixture/status"
grep -q 'Mode: git. Layout: standard. Git action: commit' "$fixture/status"
grep -q 'Completed 1 iteration(s): 1 change(s), 0 failure(s).' "$fixture/run"

# Runtime mission replacement still works in the standalone product.
printf 'BSA_RUNTIME_MISSION\n' > "$fixture/override.md"
"$bsa" run --mode git --git-action commit --prompt "$fixture/override.md" > "$fixture/override-run"
grep -q BSA_RUNTIME_MISSION "$BSA_TEST_PROMPT"
grep -q 'committed on configured-improvements' "$fixture/override-run"
if grep -q '^# Boy Scout Agent' "$BSA_TEST_PROMPT"; then exit 1; fi

# Without branch selection, BSA commits to its product default branch.
printf '%s\n' '{"harness":"custom","customCommand":["product-harness","{prompt}"],"verification":["test -s value.txt"]}' > bsa.json
"$bsa" run > "$fixture/default-run"
grep -q 'committed on bsa (' "$fixture/default-run"
[ "$(git show -s --format='%an <%ae>|%s' bsa)" = 'Boy Scout Agent <boy-scout-agent@localhost>|bsa: Correct the product fixture' ]
[ "$(git rev-parse --abbrev-ref HEAD)" = main ]
printf 'BSA product CLI smoke test passed\n'

# Current history remains readable and repeated runs can finish without changes.
"$bsa" history > "$fixture/history"
"$bsa" run > "$fixture/repeat-run"
grep -q no_candidate "$fixture/repeat-run"
[ "$(git show bsa:value.txt)" = after ]
printf 'BSA history and repeated-run smoke test passed\n'

# Rotation is upstream-owned; verify BSA's mission and branch through the real CLI.
cat > "$fixture/bin/claude" <<'HARNESS'
#!/bin/sh
if [ "$1" = --help ]; then printf '%s\n' '--print --permission-mode'; exit; fi
printf 'rotated\n' > rotation.txt
printf 'Record the rotated improvement\nSWIFT_AGENT_MISSION_COMPLETE\n'
HARNESS
chmod +x "$fixture/bin/claude"
"$bsa" run --harnesses custom,claude --count 2 > "$fixture/rotation"
grep -q '2 iteration(s): 1 change(s), 0 failure(s)' "$fixture/rotation"
[ "$(git show bsa:rotation.txt)" = rotated ]
# The default continuous mission ignores even a correctly placed completion marker.
if grep -q 'Mission completed' "$fixture/rotation"; then exit 1; fi
grep -q 'Continuous mission: keep improving' "$BSA_TEST_PROMPT"
"$bsa" history > "$fixture/rotation-history"
grep -q '\[claude\]' "$fixture/rotation-history"

# Old single-harness selection overrides a configured rotation.
printf '%s\n' '{"harnesses":["unavailable"],"customCommand":["product-harness","{prompt}"],"verification":["test -s value.txt"]}' > bsa.json
"$bsa" run --harness custom > "$fixture/single"
grep -q 'Harnesses: custom.' "$fixture/single"

# Explicit finite criteria opt in to verified completion, including unchanged work.
"$bsa" run --harness claude --count 5 --completion-criteria 'rotation.txt contains rotated' > "$fixture/completion"
grep -q 'Mission completed' "$fixture/completion"
grep -q '1 iteration(s): 0 change(s), 0 failure(s)' "$fixture/completion"
printf 'BSA rotation, single-harness compatibility, and completion smoke test passed\n'

"$bsa" run --harness claude --count 5 > "$fixture/saturation"
grep -q '2 consecutive attempts without a candidate' "$fixture/saturation"
if grep -q 'Mission completed' "$fixture/saturation"; then exit 1; fi
before=$(git rev-parse HEAD)
"$bsa" run --mode local --harness custom > "$fixture/local"
[ "$(cat value.txt)" = after ]
[ "$(git rev-parse HEAD)" = "$before" ]
printf 'BSA continuous saturation and local delivery smoke test passed\n'
