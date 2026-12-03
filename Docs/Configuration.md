# Configure delivery and execution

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
