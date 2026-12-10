# Configure delivery and execution

BSA settings live in workspace `bsa.json` or user `~/.config/bsa/config.json`.
Its defaults are Git delivery, local commits on branch `bsa`, the Boy Scout commit
identity, and the embedded mission. `bsa --help` shows the product overview;
`bsa run --help` shows the full command reference.

Configure `verification` commands for your project (or run `bsa init --preset auto`
to generate a preset `bsa.json`). Swift packages use `swift test`
automatically; otherwise BSA warns and continues when verification is unset.
Set `"verification": []` or use `--skip-checks` to skip explicitly.

For saved executor rotation and optional independent review, extend `bsa.json`:

```json
{
  "harness": {
    "rotation": ["codex", "claude"]
  },
  "reviewer": {
    "harness": "claude"
  },
  "limits": {
    "maxIterations": 6
  },
  "verification": ["python3 -m unittest discover -s tests"]
}
```

Omit `mission.name` to retain the Boy Scout mission. `bsa mission list` lists effective
workspace, user, and bundled missions. Each executor and reviewer invocation starts
a fresh conversation; history supplies continuity between iterations.

Delivery uses `"delivery": "git"` (or `"local"`) and `--delivery`. Execution
uses `"mode": "standard"`, `"io"`, or `"tasks"` and `--mode`.

Git settings use `git.action`, `git.branch`, `git.base`, and `git.identity` in JSON. Their CLI
flags are `--action`, `--branch`, `--base`, and `--identity`.

SwiftAgent supplies the shared features and their documentation:

- [Configuration](https://github.com/tadija/swift-agent/blob/main/Docs/Configuration.md):
  harness selection, verification, delivery modes, branches, and runtime overrides.
- [Missions](https://github.com/tadija/swift-agent/blob/main/Docs/Missions.md):
  replacing the embedded mission with `--prompt` or selecting `--mission`.
- [Workflows](https://github.com/tadija/swift-agent/blob/main/Docs/Workflows.md):
  independent review, JSONL output, and task queues.
- [Operations](https://github.com/tadija/swift-agent/blob/main/Docs/Operations.md):
  history, stopping, schedules, and recovery.

Use `bsa` in place of `swag` in commands and paths. The
[agent product guide](https://github.com/tadija/swift-agent/blob/main/Docs/README.md#using-an-agent-product)
explains how shared instructions apply to specialized products.

## Execution modes and task reports

`bsa run --mode tasks --count 10` processes Markdown assignments using the
Boy Scout mission as reusable guidance. Unfinished assignments resume from `wip/`;
completed assignments move to `done/` after successful delivery. Queue moves and
reports stay unstaged in the invocation workspace.

Tasks generate per-task reports and `tasks-report.md` by default. Set
`"tasks": {"reports": false}` to disable reporting, or place `task-report-template.md` in
the queue root to customize per-task reports. See the shared
[task workflow](https://github.com/tadija/swift-agent/blob/main/Docs/Workflows.md#tasks-mode)
for report placeholders and reserved filenames.

Default `missions`, `tasks`, `input`, and `output` directories accept any case and
an optional leading dot; multiple matching variants are errors. Nondefault
`tasks.path`, `io.inputPath`, and `io.outputPath` values select exact relative paths.
Use `bsa mission list` to discover missions, `bsa mission NAME` to print one,
`bsa task list|add|retry|skip` to manage the task queue, and
`bsa harness` to inspect available executors.
