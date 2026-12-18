# Install Boy Scout Agent

## Homebrew

Install precompiled binaries with the [Homebrew tap](https://github.com/tadija/homebrew-tap):

```sh
brew tap tadija/tap
brew install bsa
```

If Homebrew requires trust, run `brew trust --formula tadija/tap/bsa` and retry.
No Swift compiler is needed. Install and authenticate a supported agent CLI, or
configure Ollama, OpenAI, Anthropic, or Gemini. Update with `brew update && brew upgrade bsa`.

## Download a binary

Precompiled archives for macOS ARM64/Intel and Linux ARM64/x86-64 are distributed
through GitHub Releases. See [binary installation and release process](Releases.md)
for downloads, checksum verification, runtime requirements, and package-manager updates.

## Build from source

Requires Swift 6.1+, Git, and macOS 15+ or Linux. Install and authenticate Codex,
Claude Code, Pi, OpenCode, Antigravity, or Copilot; alternatively configure
[Ollama](https://github.com/tadija/swift-agent/blob/main/Docs/Configuration.md#ollama),
[OpenAI](https://github.com/tadija/swift-agent/blob/main/Docs/Configuration.md#openai-compatible-endpoints),
[Anthropic](https://github.com/tadija/swift-agent/blob/main/Docs/Configuration.md#anthropic-messages-api),
or [Gemini](https://github.com/tadija/swift-agent/blob/main/Docs/Configuration.md#gemini-api).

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
