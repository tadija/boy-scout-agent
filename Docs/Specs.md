# Boy Scout Agent product specification

Boy Scout Agent (`bsa`) leaves a codebase a little better than it found it.
One iteration seeks one bounded, worthwhile improvement and produces one verified
local commit when successful. No-op is preferable to speculative churn.

## Mission

[prompt.md](../Sources/bsa/prompt.md) is the canonical Boy Scout mission. Without an
explicit assignment, inspect the repository, consider at most five candidates, and prioritize correctness, reliability, warnings,
maintainability, consistency, documentation, then polish. Prefer high confidence,
low risk changes, preserve public APIs and behavior, and explore neglected areas.

SwiftAgent composes this mission with its mandatory execution contract, project
guidance, and runtime history. BSA does not repeat those instructions in its mission.
Runtime prompt overrides replace the mission through the shared CLI/configuration.
The embedded mission is continuous and has no completion criteria by default.
The default Markdown is embedded byte-for-byte into the executable. Discovery does
not select a replacement automatically. When opt-in task queue execution (`--tasks` /
`tasks.enabled`) is enabled, this mission guides the explicit assignment instead of
selecting an unrelated improvement.

## Identity and configuration

[agent.json](../Sources/bsa/agent.json) supplies the product name, executable name,
version, gitIdentity, gitBranch and update source. The entry point assembles
the generated metadata and mission. SwiftAgent derives namespaces
and branch behavior. BSA uses the standard execution mode and selects `git` delivery
with Git action `commit` on the `bsa` branch unless `git.branch` configuration or
`--branch NAME` selects another destination. CLI selection
overrides configuration.

| Product setting | Value |
| --- | --- |
| Name / executable | Boy Scout Agent / `bsa` |
| Commit identity | `Boy Scout Agent <boy-scout-agent@localhost>` |
| Commit subject / branch | `bsa: <summary> [<harness>]` (configurable via `git.includeHarness`) / `bsa` or explicit `git.branch` |
| Repository / global config | `bsa.json` / `$XDG_CONFIG_HOME/bsa/config.json` |
| History and schedules | `$XDG_DATA_HOME/bsa` |
| Git lock / stop marker | `bsa.lock` / `bsa.stop` |
| macOS schedule label | `local.bsa.ID` |
| Linux schedule units | `bsa-ID.service` / `bsa-ID.timer` |

XDG paths default to `~/.config` and `~/.local/share`. Branch selection
and ownership follow SwiftAgent’s delivery rules.
Inherited session defaults are one maximum iteration, stopping after two consecutive
empty attempts or three failures. These remain configurable upstream behavior.
Unconfigured verification uses automatic Swift checks when available; otherwise the
CLI warns and continues. Explicit `verification: []` skips project checks.
Task reports are enabled by default; queue lifecycle and directory discovery follow
SwiftAgent’s shared rules.
Optional independent review, structured events, mission discovery, and tasks mode
use the shared engine and CLI without BSA-specific restrictions. Review is disabled
by default; standard mode and continuous improvement remain the product defaults.

## Ownership

BSA depends on SwiftAgent. Its
[specification](https://github.com/tadija/swift-agent/blob/main/Docs/Specs.md)
is authoritative for the engine, CLI, configuration, verification, Git workflow,
harnesses, scheduling, cancellation, and operational guarantees.

BSA owns the mission and definition, executable entry point, version, trusted update
source, and independent install/distribution support. SwiftAgent owns the build
plugin, generated APIs and complete source update mechanism. Installed
binaries remain self-contained on macOS and Linux. `bsa update` retains atomic
replacement from BSA's GitHub `main`; see [installation](Installation.md).
The shared runtime `init` creates configuration; developer project scaffolding
is not enabled. Automatic upstream build stamps replace downstream CI metadata
mutation. Product assembly, configuration, and representative installed workflows
are tested here; scheduler, updater, and execution edge-case regressions belong
upstream. See [development](Development.md) for coverage ownership.
