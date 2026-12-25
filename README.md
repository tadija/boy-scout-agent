# Boy Scout Agent

> Always leave the campground cleaner than you found it.

Boy Scout Agent (`bsa`) finds one worthwhile codebase improvement per iteration,
verifies it, and creates a local Git commit for review. It prioritizes correctness
and reliability while preserving public behavior.

Works with Codex, Claude Code, Pi, OpenCode, Antigravity, Copilot, native
[Ollama](https://github.com/tadija/swift-agent/blob/main/Docs/Configuration.md#ollama),
[OpenAI](https://github.com/tadija/swift-agent/blob/main/Docs/Configuration.md#openai-compatible-endpoints),
[Anthropic](https://github.com/tadija/swift-agent/blob/main/Docs/Configuration.md#anthropic-messages-api),
[Gemini](https://github.com/tadija/swift-agent/blob/main/Docs/Configuration.md#gemini-api),
or custom CLI tools. Out of the box, BSA auto-detects and rotates installed harnesses
from `codex`, `claude`, and `agy`.

[Install Boy Scout Agent](Docs/Installation.md) via Homebrew, precompiled release
binaries, or source.

## First pass

In a trusted Git repository with at least one commit, make sure BSA knows how to
verify your project. Swift packages use `swift test` automatically; for other stacks,
scaffold `bsa.json` with `bsa init --preset auto` or write a minimal config:

```json
{
  "verification": ["python3 -m unittest discover -s tests"]
}
```

Run a single pass, check what it found, and bring accepted changes home:

```sh
bsa run
bsa status
bsa logs --tail 50
bsa history --limit 20 --format json

# Review the bsa branch and merge, or squash a multi-pass trail into one commit.
git diff HEAD...bsa
git merge bsa
bsa squash --branch bsa --into main --identity git --harness claude
```

BSA leaves your working tree untouched, continues the `bsa` branch across sessions,
and never pushes unless you explicitly opt in (`--action push` or `--action pr`).
Pass `--stream` for live output, `--verbose` for full commit bodies,
`--sandbox workspace|strict|container` to confine execution, or `bsa <command> --help`
for every option.

## The Boy Scout rule in practice

BSA isn't a blank prompt runner — it carries its own embedded [mission](Sources/bsa/prompt.md)
tuned for calm, compounding repository health:

- **Scout before touching** — explores neglected corners and reads recent `bsa` history to avoid repeating itself, weighing at most five candidates per pass.
- **Prioritize what matters** — picks **correctness → reliability → warnings → maintainability → consistency → documentation → polish**, in that order.
- **Leave no mess behind** — preserves public APIs and behavior, runs baseline and clean-tree verification in separate worktrees, and prefers a clean no-op over speculative churn.

## On the trail

Steer a pass toward a specific area, send BSA on an overnight patrol, pair it with an
independent reviewer, or run a full multi-stage audit:

```sh
# Steer BSA's focus without replacing its Boy Scout philosophy.
bsa run --instructions "Focus on error handling and edge-case tests; preserve public APIs."
bsa config --prompt

# Overnight patrol with harness rotation, independent review, and sandboxing.
bsa run --count 10 --duration 2h --harness codex,claude --reviewer agy --sandbox workspace
bsa schedule add --at 02:00 --days weekdays --duration 2h --count 5 --sandbox workspace
bsa schedule install <schedule-id>

# Run a full 4-stage audit flow (assess -> implement -> refine -> finalize -> squash).
bsa flow list
bsa run --flow audit --branch feature/next --base main

# Work through an explicit task queue with Boy Scout standards applied.
bsa task list
bsa task add "Harden CSV parser" --body "Reject malformed lines cleanly with unit tests."
bsa run --tasks --count 10

# Camp check and cleanup.
bsa doctor --check
bsa clean --dry-run
bsa stop
```

Save workspace defaults in `bsa.json`, reusable missions in `missions/NAME.md`, and
custom multi-stage flows in `flows/NAME.json`. See [configuration](Docs/Configuration.md)
for delivery, sandboxing, and provider settings, and
[workflows](https://github.com/tadija/swift-agent/blob/main/Docs/Workflows.md) for
multi-stage flows, independent review, JSONL events, IO mode, and task queues.

## Under the hood

BSA is a standalone single-binary product built on [SwiftAgent](https://github.com/tadija/swift-agent).
See [development](Docs/Development.md) for local builds and tests, and the
[product specification](Docs/Specs.md) for defaults, namespaces, and ownership boundaries.

---

`done for fun`
