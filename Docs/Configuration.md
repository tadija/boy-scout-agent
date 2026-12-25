# Configure delivery and execution

BSA settings live in workspace `bsa.json` or user `~/.config/bsa/config.json`
(`//` and `/* ... */` comments are supported). Its defaults are Git delivery,
local commits on branch `bsa`, the Boy Scout commit identity, and the embedded
mission. `bsa --help` shows the product overview; `bsa <command> --help` (e.g.
`bsa run --help`) shows focused command options and defaults.

Configure `verification` commands for your project (or run `bsa init --preset auto`
to generate a preset `bsa.json`). Swift packages use `swift test`
automatically; otherwise BSA warns and continues when verification is unset.
Set `"verification": []` or use `--skip-checks` to skip explicitly.

For saved executor rotation, per-harness/reviewer flags (`harnessArgs`), and optional independent review, extend `bsa.json`:

```json
{
  "executor": ["codex", "claude"],
  "reviewer": "agy",
  "harnessArgs": {
    "claude": ["--model", "claude-sonnet-4-5"],
    "reviewer": ["--effort", "high"]
  },
  "limits": {
    "maxIterations": 6
  },
  "verification": ["python3 -m unittest discover -s tests"]
}
```

When `executor` is omitted (`null`), BSA automatically rotates all installed harnesses
from `codex`, `claude`, and `agy` (or falls back to the first available among `pi`,
`opencode`, `copilot`, and `ollama`). Omit `mission.name` to retain the Boy Scout
mission. `bsa mission list` lists effective workspace, user, and bundled missions. Each
executor and reviewer invocation starts a fresh conversation; history supplies continuity
between iterations.

Workspace settings live under `workspace`: `workspace.delivery` (`"git"` or `"local"`,
CLI `--delivery`), `workspace.mode` (`"standard"` or `"io"`, CLI `--mode`),
`workspace.sandbox` (`"off"`, `"workspace"`, `"strict"`, or `"container"`, CLI `--sandbox`),
`workspace.sandboxImage`, `workspace.sandboxEnv`, `workspace.sandboxWritablePaths`,
`workspace.sandboxMemory`, `workspace.sandboxCPUs`, `workspace.protectedPaths`,
`workspace.inventorySkips`, and `workspace.secretAllowlist`. Task queue and IO path
settings live under top-level `tasks` (`tasks.enabled`, `tasks.dir`, `tasks.generateReports`,
CLI `--tasks`) and `io` (`io.inputDir`, `io.outputDir`).

Git settings use `git.action` (`commit`, `push`, `pr`, or `squash`), `git.forge` (`auto`, `github` via `gh`, or `gitlab` via
`glab`), `git.remote` (`origin` by default), `git.branch`, `git.base`, `git.identity`,
and `git.includeHarness` (`true` by default, appending `[<harness>]` to commit subjects)
in JSON. Their CLI flags are `--action`, `--forge`, `--branch`, `--base`, and `--identity`
(also supported on `bsa squash`). Native HTTP provider settings live under `providers`
(`ollama`, `openai`, `anthropic`, `gemini`, with optional `temperature` and custom `headers`),
extra CLI/reviewer flags under `harnessArgs`, named custom CLIs (supporting `{prompt}`,
`{prompt_file}`, or `{stdin}`) under `tools`, and optional session bounds (including
`limits.maxFlowStageIterations`, `limits.maxTokens`, and `limits.maxHistoryRecords`) under
`limits`. Editor validation is available via the shared
[JSON Schema](https://github.com/tadija/swift-agent/blob/main/Docs/Schemas/swag.schema.json)
(and [flow JSON Schema](https://github.com/tadija/swift-agent/blob/main/Docs/Schemas/flow.schema.json)
for multi-stage `flows/*.json` files). Pass `-C DIR` / `--workspace DIR` on any workspace
command to target another directory, and use `--trust-workspace`, `--no-workspace-config`,
or `SWAG_REQUIRE_TRUSTED_WORKSPACE=1` when working in untrusted repositories.

SwiftAgent supplies the shared features and their documentation:

- [Configuration](https://github.com/tadija/swift-agent/blob/main/Docs/Configuration.md):
  harness selection, verification, delivery modes, branches, and runtime overrides.
- [Missions](https://github.com/tadija/swift-agent/blob/main/Docs/Missions.md):
  replacing the embedded mission with `--mission NAME|PATH`.
- [Workflows](https://github.com/tadija/swift-agent/blob/main/Docs/Workflows.md):
  independent review, JSONL output, multi-stage flows, and task queues.
- [Operations](https://github.com/tadija/swift-agent/blob/main/Docs/Operations.md):
  history, stopping, schedules, and recovery.
- [Security](https://github.com/tadija/swift-agent/blob/main/Docs/Security.md):
  sandboxing, workspace configuration trust, and patch guards.

Use `bsa` in place of `swag` in commands and paths. The
[agent product guide](https://github.com/tadija/swift-agent/blob/main/Docs/README.md#using-an-agent-product)
explains how shared instructions apply to specialized products.

## Task queue and CLI utilities

`bsa run --tasks --count 10` processes Markdown assignments using the
Boy Scout mission as reusable guidance (combinable with `--mode standard` or `--mode io`).
Unfinished assignments resume from `wip/`; completed assignments move to `done/` after
successful delivery. Queue moves and reports stay unstaged in the invocation workspace.

Tasks generate per-task reports and `tasks-report.md` by default. Set
`"tasks": {"generateReports": false}` to disable reporting, or place `task-report-template.md` in
the queue root to customize per-task reports. See the shared
[task workflow](https://github.com/tadija/swift-agent/blob/main/Docs/Workflows.md#tasks-mode)
for report placeholders and reserved filenames.

Default `missions`, `flows`, `tasks`, `input`, and `output` directories accept any case and
an optional leading dot; multiple matching variants are errors. Nondefault
`tasks.dir`, `io.inputDir`, and `io.outputDir` values select exact relative paths.
Use `bsa mission list` to discover missions, `bsa mission NAME` to print one,
`bsa flow list` / `bsa flow status` / `bsa flow NAME` to inspect multi-stage flows (run with `bsa run --flow NAME|PATH`, recover with `--resume` or `--stage NAME`),
`bsa squash --branch NAME [--into BASE] [--identity VALUE] [--harness NAME]` to squash-merge a topic branch (deterministic commit message by default; pass `--harness NAME` to synthesize one from the final diff),
`bsa logs [ID] [--tail N] [--checks]` to inspect saved transcripts and check output,
`bsa task list|add|retry|skip` to manage the task queue,
`bsa harness` to inspect available executors, `bsa clean [--dry-run]` to inspect or remove
abandoned worktrees and staging artifacts, `bsa completion <zsh|bash|fish>`
for shell completions, `bsa schedule status|logs` to inspect recurring timers,
and `--format json` on inspection commands
(`status`, `history`, `doctor`, `clean`, `squash`, `harness`, `mission list`, `flow list`, `flow status`, `task list`, `schedule list`, `schedule status`).
