import XCTest
import SwiftAgentKit
@testable import bsa

final class AgentDefinitionTests: XCTestCase {
    func testEmbeddedMissionMatchesCanonicalMarkdownExactly() throws {
        let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .deletingLastPathComponent()
        XCTAssertEqual(
            AgentDefinition.boyScout.mission,
            try String(contentsOf: root.appendingPathComponent("Sources/bsa/prompt.md"), encoding: .utf8))
    }

    func testGeneratedProductMatchesDeclaration() throws {
        let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .deletingLastPathComponent()
        let json = try XCTUnwrap(
            JSONSerialization.jsonObject(with: Data(contentsOf: root.appendingPathComponent("Sources/bsa/agent.json")))
                as? [String: Any])
        let product = EmbeddedProduct.metadata
        XCTAssertEqual(product.name, json["name"] as? String)
        XCTAssertEqual(product.executableName, json["executableName"] as? String)
        XCTAssertEqual(product.version, json["version"] as? String)
        XCTAssertFalse(try XCTUnwrap(product.build).isEmpty)
        XCTAssertEqual(product.gitIdentity, json["gitIdentity"] as? String)
        XCTAssertEqual(product.gitBranch, "bsa")
        XCTAssertEqual(product.delivery, "git")
        XCTAssertEqual(product.gitAction, "commit")
        XCTAssertNil(product.mode)
        XCTAssertEqual(AgentDefinition.boyScout.gitIdentity, product.gitIdentity)
        XCTAssertEqual(product.displayVersion, "Boy Scout Agent " + product.version + (product.build.map { " (\($0))" } ?? ""))
        XCTAssertEqual(product.update?.repository, "https://github.com/tadija/boy-scout-agent.git")
        XCTAssertEqual(product.update?.reference, "main")
    }

    func testBoyScoutIdentityAndNamespaces() {
        let agent = AgentDefinition.boyScout
        XCTAssertEqual(agent.name, "Boy Scout Agent")
        XCTAssertEqual(agent.gitIdentity, "Boy Scout Agent <boy-scout-agent@localhost>")
        XCTAssertEqual(agent.executableName, "bsa")
        XCTAssertEqual(agent.delivery, .git)
        XCTAssertEqual(agent.gitBranch, "bsa")
        XCTAssertEqual(agent.gitAction, .commit)
        XCTAssertEqual(agent.mode, .standard)
        XCTAssertFalse(agent.tasks)
        XCTAssertNil(agent.completion)
        let config = Configuration(agent: agent)
        XCTAssertEqual(config.workspace.delivery, .git)
        XCTAssertEqual(config.git.action, .commit)
        XCTAssertEqual(config.workspace.mode, .standard)
        XCTAssertFalse(config.tasks.enabled)
        XCTAssertEqual(config.git.identity, agent.gitIdentity)
    }

}
