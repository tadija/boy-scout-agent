import SwiftAgent
import SwiftAgentCLI
#if os(Linux)
import Glibc
#else
import Darwin
#endif

extension AgentDefinition {
    static let boyScout = AgentDefinition(
        name: EmbeddedProduct.metadata.name, executableName: EmbeddedProduct.metadata.executableName,
        mission: EmbeddedMission.prompt,
        commitIdentity: EmbeddedProduct.metadata.commitIdentity,
        defaultMode: EmbeddedProduct.metadata.mode.flatMap(DeliveryMode.init(rawValue:)) ?? .local,
        defaultBranch: EmbeddedProduct.metadata.branch,
        defaultGitAction: EmbeddedProduct.metadata.gitAction.flatMap(GitAction.init(rawValue:)) ?? .commit,
        defaultLayout: .standard)
}

let product = EmbeddedProduct.metadata
do {
    let update = try product.update.map {
        try SourceUpdateConfiguration(repository: $0.repository, reference: $0.reference)
    }
    exit(AgentCLI.run(agent: .boyScout, version: product.displayVersion, sourceUpdate: update,
        help: CLIHelp(
            summary: "small, verified codebase improvements.",
            examples: [
                "bsa run",
                "bsa run --count 5 --harnesses codex,claude",
                "bsa run --harness codex --reviewer claude --format jsonl",
                "bsa run --instructions \"Focus on error handling; preserve public APIs.\"",
                "bsa run --mode local",
                "bsa run --git-action pr --branch improvements/docs",
                "bsa status"
            ],
            documentationURL: "https://github.com/tadija/boy-scout-agent#configure-delivery-and-execution")))
} catch {
    print(error)
    exit(1)
}
