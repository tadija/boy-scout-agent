# Boy Scout Agent

> Leave your codebase a little better than you found it.

Boy Scout Agent (`bsa`) finds one small, worthwhile codebase improvement per
iteration, verifies it, and creates a local Git commit for review. It prioritizes
correctness and reliability, preserves public behavior, and leaves the repository
unchanged when no useful candidate is found.

## Install

Precompiled archives for macOS ARM64/Intel and Linux ARM64/x86-64 are distributed
through GitHub Releases. See [binary installation and release process](Docs/Releases.md)
for downloads, checksum verification, runtime requirements, and package-manager updates.

### Build from source

Requires Swift 6.4+, Git, and macOS 13+ or Linux. Install and authenticate Codex,
Claude Code, Pi, OpenCode, or Gemini; alternatively
[configure Ollama](https://github.com/tadija/swift-agent/blob/main/Docs/Configuration.md#ollama).

```sh
git clone https://github.com/tadija/boy-scout-agent.git
cd boy-scout-agent
swift build -c release

mkdir -p "$HOME/.local/bin"
cp "$(swift build -c release --show-bin-path)/bsa" "$HOME/.local/bin/"
export PATH="$HOME/.local/bin:$PATH"

bsa --version
```

Keep `~/.local/bin` on your `PATH`. The installed executable needs no source checkout.
`bsa update` rebuilds and installs from GitHub `main`; see
[source updates](https://github.com/tadija/swift-agent/blob/main/Docs/SourceUpdates.md).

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
bsa run --instructions "Improve CSV importer errors; preserve public APIs."
bsa run --count 5 --harness claude
bsa run --count 10 --duration 1h
```

The mission is continuous: BSA keeps looking for improvements up to the configured
limits. Use `bsa config --prompt` to preview its mission and project guidance.

## Configure delivery and execution

BSA settings live in workspace `bsa.json` or user `~/.config/bsa/config.json`.
Its defaults are Git delivery, local commits on branch `bsa`, the Boy Scout commit
identity, and the embedded mission. `bsa --help` shows the product overview;
`bsa run --help` shows the full command reference.

For saved executor rotation and optional independent review, extend `bsa.json`:

```json
{
  "harnesses": ["codex", "claude"],
  "reviewerHarness": "claude",
  "maxIterations": 6,
  "verification": ["python3 -m unittest discover -s tests"]
}
```

Omit `missionName` to retain the Boy Scout mission. `bsa missions` lists effective
workspace, user, and bundled missions. Each executor and reviewer invocation starts
a fresh conversation; history supplies continuity between iterations.

Git settings use `gitAction`, `gitBranch`, and `gitIdentity` in JSON. Their CLI
flags are `--action`, `--branch`, and `--identity`.

SwiftAgent supplies the shared features and their documentation:

- [Configuration](https://github.com/tadija/swift-agent/blob/main/Docs/Configuration.md):
  harness selection, verification, delivery modes, branches, and runtime overrides.
- [Missions](https://github.com/tadija/swift-agent/blob/main/Docs/Missions.md):
  replacing the embedded mission with `--prompt` or selecting `--mission`.
- [Workflows](https://github.com/tadija/swift-agent/blob/main/Docs/Workflows.md):
  independent review, JSONL output, and task queues.
- [Operations](https://github.com/tadija/swift-agent/blob/main/Docs/Operations.md):
  history, stopping, schedules, and recovery.

Use `bsa` in place of `swift-agent` in commands and paths. The
[agent product guide](https://github.com/tadija/swift-agent/blob/main/Docs/README.md#using-an-agent-product)
explains how shared instructions apply to specialized products.

## Development

[SwiftAgent](https://github.com/tadija/swift-agent) supplies the engine, shared CLI,
build tooling, and updater. BSA supplies its [mission](Sources/bsa/prompt.md),
[product declaration](Sources/bsa/agent.json), and [entry point](Sources/bsa/main.swift).
See the [development guide](Docs/Development.md) for build and test commands, and
the [specification](SPEC.md) for product behavior and coverage ownership.

---

`done for fun`
