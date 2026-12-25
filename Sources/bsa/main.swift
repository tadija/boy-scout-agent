import SwiftAgentKit
#if os(Linux)
    import Glibc
#else
    import Darwin
#endif

extension AgentDefinition {
    static let boyScout = AgentDefinition(
        name: EmbeddedProduct.metadata.name, executableName: EmbeddedProduct.metadata.executableName,
        mission: EmbeddedMission.prompt, gitIdentity: EmbeddedProduct.metadata.gitIdentity,
        delivery: EmbeddedProduct.metadata.delivery.flatMap(Delivery.init(rawValue:)) ?? .local,
        gitBranch: EmbeddedProduct.metadata.gitBranch,
        gitAction: EmbeddedProduct.metadata.gitAction.flatMap(GitAction.init(rawValue:)) ?? .commit,
        mode: EmbeddedProduct.metadata.mode.flatMap(ExecutionMode.init(rawValue:)) ?? .standard,
        tasks: EmbeddedProduct.metadata.tasks ?? false, templates: try! TemplateCatalog(overrides: EmbeddedTemplates.overrides))
}

let product = EmbeddedProduct.metadata
let arguments = Array(CommandLine.arguments.dropFirst())

do {
    let update = try product.update.map { try SourceUpdateConfiguration(repository: $0.repository, reference: $0.reference) }
    exit(
        await AgentCLI.run(
            agent: .boyScout, arguments: arguments, version: product.displayVersion, sourceUpdate: update,
            help: BSA.configuration))
} catch {
    print(error)
    exit(1)
}

// MARK: - Product presentation

/// Product-owned overview and examples; command and option handling stays in SwiftAgentKit.
enum BSA {
    static let configuration = CLIHelp(
        summary: "small, verified codebase improvements.",
        examples: [
            "bsa run", "bsa run --count 5 --harness codex,claude", "bsa run --harness codex --reviewer agy --format jsonl",
            "bsa run --instructions \"Focus on error handling; preserve public APIs.\"", "bsa run --delivery local",
            "bsa run --action pr --branch improvements/docs", "bsa run --flow audit --branch feature/next --base main",
        ], documentationURL: "https://github.com/tadija/boy-scout-agent/blob/main/Docs/Configuration.md",
        overview: "Find a small improvement, verify it, and create a local commit on the bsa branch.")

}
