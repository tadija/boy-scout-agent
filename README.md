# Boy Scout Agent

> Leave your codebase a little better than you found it.

Boy Scout Agent (`bsa`) finds one small, worthwhile codebase improvement per
iteration, verifies it, and creates a local Git commit for review. It prioritizes
correctness and reliability, preserves public behavior, and leaves the repository
unchanged when no useful candidate is found.

## Install

### Homebrew

Install precompiled binaries with the [Homebrew tap](https://github.com/tadija/homebrew-tap):

```sh
brew tap tadija/tap
brew install bsa
```

If Homebrew requires trust, run `brew trust --formula tadija/tap/bsa` and retry.
No Swift compiler is needed. Install and authenticate a supported agent CLI, or
configure Ollama. Update with `brew update && brew upgrade bsa`.

### Download a binary

Precompiled archives for macOS ARM64/Intel and Linux ARM64/x86-64 are distributed
through GitHub Releases. See [binary installation and release process](Docs/Releases.md)
for downloads, checksum verification, runtime requirements, and package-manager updates.

### Build from source

Requires Swift 6.4+, Git, and macOS 13+ or Linux. Install and authenticate Codex,
Claude Code, Pi, OpenCode, or Gemini; alternatively
[configure Ollama](https://github.com/tadija/swift-agent/blob/main/Docs/Configuration.md#ollama).

```sh
git clone https://github.com/tadija/boy-scout-agent.git
./boy-scout-agent/install.sh

"$HOME/.local/bin/bsa" --version
```

The script builds a release binary and installs it to `~/.local/bin`. To choose
another destination, run `INSTALL_DIR=/path/to/bin ./boy-scout-agent/install.sh`.
Keep the install directory on your `PATH`. The installed executable needs no source checkout.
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

The mission is continuous: BSA keeps looking for improvements up to the configured
limits. Use `bsa config --prompt` to preview its mission and project guidance.
See [configuration](Docs/Configuration.md) for delivery, executor rotation, and
independent review settings.

## Development

[SwiftAgent](https://github.com/tadija/swift-agent) supplies the engine, shared CLI,
build tooling, and updater. BSA supplies its [mission](Sources/bsa/prompt.md),
[product declaration](Sources/bsa/agent.json), and [entry point](Sources/bsa/main.swift).
See the [development guide](Docs/Development.md) for build and test commands, and
the [specification](Docs/Specs.md) for product behavior and coverage ownership.

---

`done for fun`
