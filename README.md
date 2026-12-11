# Boy Scout Agent

> Leave your codebase a little better than you found it.

Boy Scout Agent (`bsa`) finds one worthwhile codebase improvement per iteration,
verifies it, and creates a local Git commit for review. It prioritizes correctness
and reliability while preserving public behavior.

[Install Boy Scout Agent](Docs/Installation.md) with Homebrew, a binary download, or a source build.

Before running, install and authenticate Codex, Claude Code, Pi, OpenCode, Gemini, Antigravity (`agy`), or GitHub Copilot,
or configure [Ollama](https://github.com/tadija/swift-agent/blob/main/Docs/Configuration.md#ollama)
or an [OpenAI](https://github.com/tadija/swift-agent/blob/main/Docs/Configuration.md#openai-compatible-endpoints)-compatible endpoint.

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
bsa history --limit 20 --format json
bsa doctor --check

git diff HEAD...bsa
git merge bsa
```

Run `bsa <command> --help` for full options on any command. BSA uses isolated Git
worktrees and continues the `bsa` branch across runs. Nothing is pushed by default.
Use `--branch NAME` for another branch, `--delivery local` for edits without a
commit, `--sandbox workspace` for opt-in OS write sandboxing (`sandbox-exec` on
macOS, `bwrap` on Linux), or `--verbose` to stream live harness output. See
[configuration](Docs/Configuration.md) for delivery and verification.

## Guide the mission

The [built-in mission](Sources/bsa/prompt.md) looks for focused improvements;
no prompt file is needed. Add guidance, choose another mission, or process queued
assignments:

```sh
# Guide or replace the mission.
bsa run --instructions "Focus on error handling; preserve public APIs."
bsa run --prompt mission.md
bsa config --prompt

# Explore and select reusable missions.
bsa mission list
bsa mission documentation
bsa run --mission documentation --count 3

# Set run limits and choose executors or review.
bsa run --count 5 --harness claude
bsa run --count 10 --duration 1h
bsa run --count 6 --harness codex,claude --reviewer gemini

# Manage and process Markdown assignments in tasks/ or stop an active run.
bsa task add "Harden input parsing" --body "Reject malformed lines cleanly."
bsa task list
bsa run --mode tasks --count 10
bsa stop
```

The Boy Scout mission runs until its configured limits; finite missions can stop
after verified completion. See [configuration](Docs/Configuration.md) for mission
overrides, executor rotation, and review, and
[workflows](https://github.com/tadija/swift-agent/blob/main/Docs/Workflows.md)
for task queues, reports, and IO mode.

## Development

[SwiftAgent](https://github.com/tadija/swift-agent) supplies the engine and shared
tooling. See the [development guide](Docs/Development.md) for builds and tests,
and the [specification](Docs/Specs.md) for product behavior and ownership.

---

`done for fun`
