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
grep -q 'bsa run --harness codex --reviewer claude --format jsonl' "$fixture/help"
grep -q -- '--reviewer NAME' "$fixture/help"
grep -q -- '--format FORMAT' "$fixture/help"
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

# Optional upstream workflows retain BSA's identity, mission, and Git defaults.
mkdir "$fixture/review-project"
cd "$fixture/review-project"
git init -q -b main
git config user.name 'BSA Test'
git config user.email bsa@example.invalid
printf 'before\n' > value.txt
cat > "$fixture/bin/product-reviewer" <<'HARNESS'
#!/bin/sh
test ! -e .git && test "$(cat value.txt)" = after || exit 1
printf '{"accepted":true,"reason":"BSA_PRIVATE_REVIEW_REASON"}\n'
HARNESS
chmod +x "$fixture/bin/product-reviewer"
printf '%s\n' '{"harness":"custom","customCommand":["product-harness","{prompt}"],"reviewerHarness":"custom","reviewerCommand":["product-reviewer","{prompt}"],"verification":["test -s value.txt"]}' > bsa.json
git add .
git commit -qm Initial
"$bsa" run --reviewer custom --format jsonl > "$fixture/accepted.jsonl"
[ "$(git show bsa:value.txt)" = after ]
grep -q '^# Boy Scout Agent' "$BSA_TEST_PROMPT"
"$bsa" status > "$fixture/review-status"
grep -q BSA_PRIVATE_REVIEW_REASON "$fixture/review-status"

cat > "$fixture/bin/product-reviewer" <<'HARNESS'
#!/bin/sh
printf '{"accepted":false,"reason":"BSA_PRIVATE_REJECTION"}\n'
HARNESS
if "$bsa" run --branch rejected --format jsonl > "$fixture/rejected.jsonl" 2> "$fixture/rejected.err"; then exit 1; fi
if git show-ref --verify --quiet refs/heads/rejected; then exit 1; fi
[ "$(cat value.txt)" = before ]

# Discovery requires explicit selection; merely finding files cannot replace BSA.
mkdir -p missions "$XDG_CONFIG_HOME/bsa/missions"
printf 'BSA_USER_MISSION\n' > "$XDG_CONFIG_HOME/bsa/missions/documentation.md"
printf 'BSA_WORKSPACE_MISSION\n' > missions/documentation.md
"$bsa" missions > "$fixture/missions"
grep -q 'documentation \[workspace\]' "$fixture/missions"
"$bsa" missions documentation > "$fixture/discovered.md" 2> "$fixture/origin"
grep -q '^BSA_WORKSPACE_MISSION' "$fixture/discovered.md"
"$bsa" config --prompt > "$fixture/default-prompt"
grep -q '^# Boy Scout Agent' "$fixture/default-prompt"
"$bsa" run --mission documentation --branch discovered --format jsonl > "$fixture/discovered.jsonl" 2> "$fixture/discovered.err" && exit 1
# The rejecting reviewer still blocks an explicitly selected discovered mission.
grep -q BSA_WORKSPACE_MISSION "$BSA_TEST_PROMPT"

# Tasks add finite assignments to the embedded guidance; queue moves stay unstaged.
cat > "$fixture/bin/task-harness" <<'HARNESS'
#!/bin/sh
printf '%s\n' "$1" > "$BSA_TEST_PROMPT"
printf 'after\n' > value.txt
printf 'Complete the assigned improvement\nSWIFT_AGENT_MISSION_COMPLETE\n'
HARNESS
chmod +x "$fixture/bin/task-harness"
cat > "$fixture/bin/product-reviewer" <<'HARNESS'
#!/bin/sh
test "$(cat value.txt)" = after || exit 1
printf '{"accepted":true,"reason":"BSA_PRIVATE_REVIEW_REASON"}\n'
HARNESS
printf '%s\n' '{"harness":"custom","customCommand":["task-harness","{prompt}"],"reviewerHarness":"custom","reviewerCommand":["product-reviewer","{prompt}"],"verification":["test -s value.txt"]}' > bsa.json
mkdir tasks
printf 'BSA_ASSIGNED_TASK: correct value.txt to after.\n' > tasks/001-improve.md
"$bsa" run --layout tasks --count 3 --format jsonl > "$fixture/tasks.jsonl"
[ -f tasks/done/001-improve.md ]
grep -q '^# Boy Scout Agent' "$BSA_TEST_PROMPT"
grep -q BSA_ASSIGNED_TASK "$BSA_TEST_PROMPT"
[ -z "$(git diff --cached --name-only)" ]
[ "$(git rev-parse --abbrev-ref HEAD)" = main ]

# Parse every line, rather than accepting text that merely resembles JSON.
swift - "$fixture" <<'SWIFT'
import Foundation
let root = URL(fileURLWithPath: CommandLine.arguments[1])
func events(_ name: String) throws -> [[String: Any]] {
    let text = try String(contentsOf: root.appendingPathComponent(name + ".jsonl"), encoding: .utf8)
    precondition(!text.contains("BSA_PRIVATE") && !text.contains("BSA_GLOBAL_GUIDANCE"))
    let values = try text.split(separator: "\n").map {
        try JSONSerialization.jsonObject(with: Data($0.utf8)) as! [String: Any]
    }
    precondition(values.first?["type"] as? String == "run_started")
    precondition(values.last?["type"] as? String == "run_finished")
    precondition(values.allSatisfy { $0["schemaVersion"] as? Int == 1 })
    precondition(Set(values.compactMap { $0["sessionID"] as? String }).count == 1)
    return values
}
let accepted = try events("accepted")
precondition(accepted.contains { $0["type"] as? String == "review_finished" && $0["outcome"] as? String == "accepted" })
precondition(accepted.contains { $0["type"] as? String == "delivery_finished" && $0["branch"] as? String == "bsa" })
for name in ["rejected", "discovered"] {
    let rejected = try events(name)
    precondition(rejected.contains { $0["outcome"] as? String == "review_rejected" })
    precondition(!rejected.contains { $0["type"] as? String == "delivery_finished" })
}
let tasks = try events("tasks")
precondition(tasks.contains { $0["type"] as? String == "task_completed" })
precondition(tasks.last?["outcome"] as? String == "tasks_empty")
SWIFT
printf 'BSA independent review, JSONL, mission discovery, and tasks smoke test passed\n'
