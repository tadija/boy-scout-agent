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
    exit(AgentCLI.run(agent: .boyScout, version: product.displayVersion, sourceUpdate: update))
} catch {
    print(error)
    exit(1)
}
