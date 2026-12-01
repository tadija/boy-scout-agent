# Development

Build and test the product from the repository root:

```sh
swift build --product bsa
swift test --parallel --num-workers 4
swift build -c release --product bsa

mkdir -p /tmp/bsa-bin
cp "$(swift build -c release --show-bin-path)/bsa" /tmp/bsa-bin/

sh Tests/Integration/cli-smoke.sh /tmp/bsa-bin/bsa
```

The smoke test runs an installed executable against disposable fixtures with
deterministic harnesses. It checks product assembly, mission overrides, configuration,
branch defaults, rotation, independent review, JSONL events, discovery, and tasks.
No live model services are used.

BSA owns its mission, product metadata, executable entry point, and distribution.
Shared engine, CLI, scheduler, and updater regressions belong in SwiftAgent.
See the [product specification](../SPEC.md#ownership) for coverage ownership.

## Updating SwiftAgent

`Package.swift` declares the supported SwiftAgent release range. When adopting a
new API, update the dependency requirement to a release that contains it and
resolve dependencies before building. `Package.resolved` records the resolved
revision; custom help is configured in `Sources/bsa/main.swift`.
