# Boy Scout Agent

> Leave your codebase a little better than you found it.

Boy Scout Agent (`bsa`) finds one small, worthwhile codebase improvement per
iteration, verifies it, and creates a local Git commit for review. It prioritizes
correctness and reliability, preserves public behavior, and leaves the repository
unchanged when no useful candidate is found.

## Install

Requires Swift, Git, and macOS or Linux. Install and authenticate Codex,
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

Each iteration starts a fresh agent. Runs stop at their limits or after repeated
empty attempts or failures. Use `bsa history` to review outcomes and `bsa stop`
to request cancellation.

To replace the mission, write your objective and constraints in Markdown:

```sh
bsa run --prompt ./missions/improve-docs.md
```

`bsa missions` discovers workspace `missions/*.md`, user
`~/.config/bsa/missions/*.md`, and bundled examples. Selection is explicit with
`--mission NAME`; discovery never replaces the embedded Boy Scout mission by itself.

## Configure delivery and execution

```sh
# Leave verified edits without commits
bsa run --mode local

# Commit to another branch using your Git identity
bsa run --branch improvements/docs --identity git

# Push a topic branch and open or reuse a pull request (requires gh)
bsa run --git-action pr --branch improvements/docs

# Rotate harnesses across up to six attempts
bsa run --count 6 --harnesses codex,claude

# Independently review verified results before delivery
bsa run --harness codex --reviewer claude

# Stream machine-readable lifecycle events (diagnostics stay on stderr)
bsa run --format jsonl > events.jsonl
```

Review is optional and complements verification. To configure rotation and review:

```json
{
  "harnesses": ["codex", "claude"],
  "reviewerHarness": "claude",
  "maxIterations": 6,
  "verification": ["python3 -m unittest discover -s tests"]
}
```

The standard layout remains the default. For explicit codebase assignments, place
Markdown files in `tasks/` and run `bsa run --layout tasks --count 10`.
SwiftAgent manages `wip/` and `done/` in the invocation workspace; queue moves stay
unstaged. The embedded mission guides each task. See upstream
[workflows](https://github.com/tadija/swift-agent/blob/main/Docs/Workflows.md)
for review, events, and task lifecycle details.

Runtime settings belong in `bsa.json` or `~/.config/bsa/config.json`; CLI options
override them. Use `bsa config` to inspect settings, `bsa config --prompt` to
preview the resolved mission and execution contract, and `bsa --help` for options.

See SwiftAgent's [configuration](https://github.com/tadija/swift-agent/blob/main/Docs/Configuration.md)
and [operations](https://github.com/tadija/swift-agent/blob/main/Docs/Operations.md)
guides for verification, harnesses, schedules, state paths, and recovery. Use `bsa`
in place of `swift-agent` in runtime commands and paths.

## Development

[SwiftAgent](https://github.com/tadija/swift-agent) supplies the engine, shared CLI,
build tooling, and updater. BSA supplies its [mission](Sources/bsa/prompt.md),
[product declaration](Sources/bsa/agent.json), and [entry point](Sources/bsa/main.swift).
See the [development guide](Docs/Development.md) for build and test commands, and
the [specification](SPEC.md) for product behavior and coverage ownership.
