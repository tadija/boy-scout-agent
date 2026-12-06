# Development

Build and test the product from the repository root:

```sh
swift build --product bsa
swift test
swift build -c release --product bsa

mkdir -p /tmp/bsa-bin
cp "$(swift build -c release --show-bin-path)/bsa" /tmp/bsa-bin/

sh Tests/Integration/cli-smoke.sh /tmp/bsa-bin/bsa
```

Unit tests check the embedded mission, generated product metadata, and BSA defaults.
`ProductTests.swift` also runs one real Git-backed iteration to verify that the
assembled product resolves its mission and creates a commit with BSA's branch,
author, and subject. Its small fixture stays local to that test; the shared
`RepositoryTestCase` remains in SwiftAgent. The installed CLI smoke test uses one
disposable repository and a deterministic harness to check BSA help, version,
configuration/state namespaces, embedded and replacement missions, default branch,
and commit identity. No live model services are used.

Shared repository fixtures and execution regressions belong to
[SwiftAgent's test suite](https://github.com/tadija/swift-agent/blob/main/Docs/Tests.md).
BSA does not repeat rotation, review, JSONL, tasks, or stopping tests here.

BSA owns its mission, product metadata, executable entry point, and distribution.
Shared engine, CLI, scheduler, and updater regressions belong in SwiftAgent.
See the [product specification](Specs.md#ownership) for coverage ownership.

## Updating SwiftAgent

`Package.swift` supports SwiftAgent 0.3.x starting at 0.3.1 through the
`SwiftAgentKit` library. `Package.resolved` records the exact tested release. Run
`swift package update swift-agent` to adopt newer compatible releases, then rerun
the product checks before committing the updated lockfile.
`Sources/bsa/main.swift` owns the concise overview and product examples.
The entry point passes overview text and examples through SwiftAgent’s CLIHelp;
the shared CLI renders top-level help and its aliases. Command help such as
`bsa run --help` retains SwiftAgent’s complete command and option reference.

## Shared coverage

The product smoke test keeps BSA's identity, namespaces, defaults, and mission
assembly. Shared behavior is covered in SwiftAgent:

| Behavior | Upstream coverage |
| --- | --- |
| Repeated runs and mission overrides | [package-consumer-smoke.sh](https://github.com/tadija/swift-agent/blob/main/Tests/Integration/package-consumer-smoke.sh) |
| Rotation, CLI harness precedence, explicit completion, saturation | [missions-smoke.sh](https://github.com/tadija/swift-agent/blob/main/Tests/Integration/missions-smoke.sh) |
| Mission discovery and embedded fallback | [MissionDiscoveryTests.swift](https://github.com/tadija/swift-agent/blob/main/Tests/SwiftAgentTests/MissionDiscoveryTests.swift) |
| Review, JSONL schema/privacy, task lifecycle | [workflows-smoke.swift](https://github.com/tadija/swift-agent/blob/main/Tests/Integration/workflows-smoke.swift), [ReviewExecutionTests.swift](https://github.com/tadija/swift-agent/blob/main/Tests/SwiftAgentTests/ReviewExecutionTests.swift), [TasksTests.swift](https://github.com/tadija/swift-agent/blob/main/Tests/SwiftAgentTests/TasksTests.swift) |
| Local and Git delivery, branch/config precedence | [DeliveryTests.swift](https://github.com/tadija/swift-agent/blob/main/Tests/SwiftAgentTests/DeliveryTests.swift), [cli-commands-smoke.sh](https://github.com/tadija/swift-agent/blob/main/Tests/Integration/cli-commands-smoke.sh) |

## Formatting

Use the shared `.swift-format` configuration (four spaces, 128 columns):

```sh
swift format format --in-place --recursive Package.swift Sources Tests
swift format lint --strict --recursive Package.swift Sources Tests
```

## Continuous integration

Branch pushes and pull requests run unit tests on macOS and Linux. BSA also
runs its product CLI smoke test against the debug build. Release validation
runs the full integration checks, release builds, and CLI smoke tests before
binary packaging and publication.

## Product templates

BSA uses SwiftAgent's embedded Markdown template catalog. Optional overrides live
under `Sources/bsa/Templates/`, with paths matching upstream template IDs:
`Missions/documentation.md` replaces `missions.documentation`, for example.
Add `Templates` to the executable target's `exclude` list when that directory
is present. The build plugin validates and embeds replacements; installed binaries
need no template files. Rebuild after editing an override.

The product catalog replaces whole documents. Workspace and user mission files,
and a queue's `task-report-template.md`, retain precedence. See [SwiftAgent's template guide](https://github.com/tadija/swift-agent/blob/main/Docs/Templates.md)
for supported IDs and placeholders.
