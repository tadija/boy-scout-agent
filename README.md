# Boy Scout Agent

> Leave your codebase a little better than you found it.

Boy Scout Agent (`bsa`) finds one small, worthwhile codebase improvement per
iteration, verifies it, and creates a local Git commit for review. It prioritizes
correctness and reliability, preserves public behavior, and leaves the repository
unchanged when no useful candidate is found.

[Install Boy Scout Agent](Docs/Installation.md) with Homebrew, a binary download, or a source build.

Before running, install and authenticate Codex, Claude Code, Pi, OpenCode, or Gemini,
or [configure Ollama](https://github.com/tadija/swift-agent/blob/main/Docs/Configuration.md#ollama).

## Run and review

In a trusted Git repository with at least one commit, configure verification first.
Swift packages use `swift test` automatically. For other projects, add your checks
to `bsa.json`, for example:

```json
{
  "verification": ["python3 -m unittest discover -s tests"]
}
```

Then run one iteration and review the result:

```sh
bsa run
bsa status
bsa history
git diff HEAD...bsa
# Merge after reviewing any commits on the bsa branch.
git merge bsa
```

BSA works in isolated Git worktrees and commits to the `bsa` branch; subsequent
runs continue that branch. Nothing is pushed by default. Use `--branch NAME` for
another branch or `--mode local` to leave verified edits in the current checkout
without committing. Tools and checks run with your account's permissions;
worktrees are not a filesystem sandbox.

## Guide the mission

The [built-in mission](Sources/bsa/prompt.md) selects one high-confidence,
low-risk improvement, from correctness fixes to documentation and polish.
No prompt file is needed. Add project guidance or allow more attempts:

```sh
# Give the CSV importer a bedside manner.
bsa run --instructions "Make CSV import errors explain which row failed and how to fix it."
# Send a scout into the dusty corners.
bsa run --instructions "Find an overlooked edge case and add a focused regression test."
# Help the next person get to their first successful run.
bsa run --instructions "Try the README quickstart; fix one confusing or missing step."
# Leave the campsite tidier without moving the tents.
bsa run --instructions "Replace one misleading name or stale comment; preserve public APIs."

bsa run --count 5 --harness claude
bsa run --count 10 --duration 1h
```

Explore reusable missions or process a queue of Markdown assignments with BSA's guidance:

```sh
bsa mission list
bsa mission documentation
bsa run --mission documentation --count 3
bsa run --layout tasks --count 10
bsa run --count 6 --harnesses codex,claude --reviewer claude
```

Tasks resume unfinished work first and generate progress reports. See
[workflows](https://github.com/tadija/swift-agent/blob/main/Docs/Workflows.md)
for task lifecycle, reports, IO layout, and JSONL output.

Use `bsa run --prompt mission.md` to replace the embedded mission, or save reusable
missions in `missions/NAME.md` and select them with `--mission NAME`. Workspace
missions take precedence over user missions in `~/.config/bsa/missions/`, then
bundled missions. Finite missions stop after verified completion.

The built-in Boy Scout mission is continuous: BSA keeps looking for improvements up to the configured
limits. Use `bsa config --prompt` to preview its mission and project guidance.
See [configuration](Docs/Configuration.md) for delivery, executor rotation, and
independent review settings. Use `bsa stop` to request cancellation.

## Development

[SwiftAgent](https://github.com/tadija/swift-agent) supplies the engine, shared CLI,
build tooling, and updater. BSA supplies its [mission](Sources/bsa/prompt.md),
[product declaration](Sources/bsa/agent.json), and [entry point](Sources/bsa/main.swift).
See the [development guide](Docs/Development.md) for build and test commands, and
the [specification](Docs/Specs.md) for product behavior and coverage ownership.

---

`done for fun`
