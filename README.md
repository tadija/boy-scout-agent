# Boy Scout Agent

> Leave your codebase a little better than you found it.

Boy Scout Agent (`bsa`) finds a small, worthwhile improvement, verifies it, and
creates a local Git commit to review. It prioritizes correctness and reliability.
No useful candidate is a valid outcome.

## Install

Requires Swift, Git, and macOS or Linux. Install and authenticate Codex,
Claude Code, Pi, OpenCode, or Gemini; alternatively use
[Ollama](https://github.com/tadija/swift-agent/blob/main/Docs/Configuration.md#ollama).

```sh
git clone https://github.com/tadija/boy-scout-agent.git
cd boy-scout-agent
swift build -c release

mkdir -p "$HOME/.local/bin"
cp .build/release/bsa "$HOME/.local/bin/"
export PATH="$HOME/.local/bin:$PATH"

bsa --version
```

Keep `~/.local/bin` on your `PATH`. The installed executable needs no source checkout.
Run `bsa update` to build and install GitHub `main`; updates require Swift, network
access, and a writable installation directory. See [source updates](https://github.com/tadija/swift-agent/blob/main/Docs/SourceUpdates.md).

## Get started

In a trusted Git repository with at least one commit:

```sh
bsa run
bsa status

git diff HEAD...bsa
git merge bsa
```

BSA isolates work in Git worktrees and commits verified changes to the `bsa`
branch; later runs continue it. Review before merging or pushing. Use
`--branch NAME` to choose another branch. Tools and checks run with your account's
privileges, so use trusted projects and commands.

Swift packages use `swift test` automatically. For other projects, set your checks
in `bsa.json`:

```json
{
  "verification": ["python3 -m unittest discover -s tests"]
}
```

## Usage

```sh
# Focus the mission
bsa run --instructions "Improve CSV importer errors; preserve public APIs."

# Try up to five improvements
bsa run --count 5 --harness claude

# Rotate harnesses sequentially across up to six attempts
bsa run --count 6 --harnesses codex,claude

# Commit to a specific branch using your Git identity
bsa run --branch improvements/docs --identity git

# Leave verified edits in the current checkout without committing
bsa run --mode local

# Push a topic branch and open or reuse a pull request
bsa run --git-action pr --branch improvements/docs

# Try up to ten improvements within an hour
bsa run --count 10 --duration 1h

# Replace the mission with your own Markdown
bsa run --prompt ./missions/improve-docs.md

# Review results or stop an active session
bsa history
bsa stop
```

BSA defaults to `mode: git`, `gitAction: commit`, and the standard workspace layout.
Use `--mode local` for verified edits without commits, or `--git-action push`
and `--git-action pr` to publish explicitly. Use `--identity git` for your Git identity.

BSA stays continuous by default, stopping at configured limits or repeated empty/failed
attempts. Finite assignments can opt in with `--completion-criteria TEXT`.
Configure rotation with `"harnesses": ["codex", "claude"]`; existing `harness`
settings still work, and `--harness NAME` clears a configured rotation.
See the [specification](SPEC.md) for rotation and completion details.

Use `bsa config` to inspect settings, `bsa config --prompt` to preview the prompt,
and `bsa --help` for commands. Configuration lives in `bsa.json` and
`~/.config/bsa/config.json`; state lives in `~/.local/share/bsa`, with XDG overrides.

See SwiftAgent's [configuration](https://github.com/tadija/swift-agent/blob/main/Docs/Configuration.md)
and [operations](https://github.com/tadija/swift-agent/blob/main/Docs/Operations.md)
guides for further details, including recurring schedules. Use `bsa` in place of
`swift-agent` in runtime commands and paths.

## Development

[SwiftAgent](https://github.com/tadija/swift-agent) supplies the engine, CLI, build
tooling, and updater. BSA supplies its [mission](Sources/bsa/prompt.md),
[product declaration](Sources/bsa/agent.json), and [entry point](Sources/bsa/main.swift).
See the [specification](SPEC.md) for product details and coverage ownership.

```sh
swift build --product bsa
swift test --parallel --num-workers 4
swift build -c release

mkdir -p /tmp/bsa-bin
cp .build/release/bsa /tmp/bsa-bin/

sh Tests/Integration/cli-smoke.sh /tmp/bsa-bin/bsa
```

---

`done for fun`
