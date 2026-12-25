import XCTest
import SwiftAgentKit
@testable import bsa

final class ProductTests: XCTestCase {
    func testBSAConfigurationAndCommitIdentity() async throws {
        let files = FileManager.default
        let temporary = files.temporaryDirectory.appendingPathComponent("bsa-product-" + UUID().uuidString)
        let checkout = temporary.appendingPathComponent("project")
        try files.createDirectory(at: checkout, withIntermediateDirectories: true)
        defer { try? files.removeItem(at: temporary) }
        let commands = CommandRunner()
        @Sendable func write(_ path: String, _ contents: String, at directory: URL) throws {
            try Data(contents.utf8).write(to: directory.appendingPathComponent(path))
        }
        @discardableResult func git(_ arguments: [String]) throws -> String {
            let result = try commands.run("/usr/bin/env", ["git"] + arguments, cwd: checkout, cancellable: false)
            guard result.status == 0 else { throw AgentError.message(result.output) }
            return result.output.trimmingCharacters(in: .whitespacesAndNewlines)
        }
        try git(["init", "-q", "-b", "main"])
        try write("value.txt", "before\n", at: checkout)
        try write("bsa.json", "{\"verification\":[\"test -s value.txt\"]}", at: checkout)
        try git(["add", "."])
        try git(["-c", "user.name=BSA Test", "-c", "user.email=test@example.invalid", "commit", "-qm", "Initial"])

        let repo = try Workspace(at: checkout)
        let config = try Configuration.load(workspace: repo, agent: .boyScout)
        XCTAssertEqual(config.workspace.delivery, .git)
        XCTAssertEqual(config.git.action, .commit)
        XCTAssertEqual(config.workspace.mode, .standard)
        let mission = try config.resolvedMission(workspace: repo, agent: .boyScout)
        XCTAssertEqual(mission.origin, "embedded")
        XCTAssertEqual(mission.markdown, AgentDefinition.boyScout.mission)
        XCTAssertNil(mission.completion)
        XCTAssertFalse(config.tasks.enabled)
        XCTAssertEqual(config.git.identity, "Boy Scout Agent <boy-scout-agent@localhost>")
        XCTAssertTrue(config.git.includeHarness)
        let harness = ProductHarness { cwd in
            try write("value.txt", "after\n", at: cwd)
            return CommandResult(status: 0, output: "Correct the value fixture", timedOut: false)
        }
        let first = try await Runner(agent: .boyScout).run(
            at: checkout, harness: harness, dataDirectory: temporary.appendingPathComponent("state"))
        XCTAssertEqual(first.outcome, .committed, first.detail ?? "")
        XCTAssertEqual(first.branch, "bsa")
        XCTAssertEqual(first.delivery, .git)
        XCTAssertEqual(first.gitAction, .commit)
        XCTAssertEqual(first.mode, .standard)
        XCTAssertEqual(
            try git(["show", "-s", "--format=%an <%ae>|%s", first.branch]),
            "Boy Scout Agent <boy-scout-agent@localhost>|bsa: Correct the value fixture [product-fixture]")
    }
}

private struct ProductHarness: HarnessAdapter {
    let name = "product-fixture"
    let action: @Sendable (URL) throws -> CommandResult
    func detect(in directory: URL) async throws {}
    func run(prompt: String, cwd: URL, timeout: TimeInterval) async throws -> CommandResult { try action(cwd) }
}
