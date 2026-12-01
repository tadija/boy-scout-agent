import XCTest
import SwiftAgent
@testable import bsa

final class ProductTests: RepositoryTestCase {
    func testBSAConfigurationAndCommitIdentity() throws {
        let repo = try Workspace(at: checkout)
        let config = try Configuration.load(workspace: repo, agent: .boyScout)
        XCTAssertEqual(config.mode, .git)
        XCTAssertEqual(config.gitAction, .commit)
        XCTAssertEqual(config.layout, .standard)
        let mission = try config.resolvedMission(workspace: repo, agent: .boyScout)
        XCTAssertEqual(mission.origin, "embedded")
        XCTAssertEqual(mission.markdown, AgentDefinition.boyScout.mission)
        XCTAssertNil(mission.completionCriteria)
        XCTAssertEqual(config.commitIdentity, "Boy Scout Agent <boy-scout-agent@localhost>")
        let first = try run { cwd in
            try self.write("value.txt", "after\n", at: cwd)
            return self.success()
        }
        XCTAssertEqual(first.outcome, "committed", first.detail ?? "")
        XCTAssertEqual(first.branch, "bsa")
        XCTAssertEqual(first.mode, .git)
        XCTAssertEqual(first.gitAction, .commit)
        XCTAssertEqual(first.layout, .standard)
        XCTAssertEqual(try git(["show", "-s", "--format=%an <%ae>|%s", first.branch]),
                       "Boy Scout Agent <boy-scout-agent@localhost>|bsa: Correct the value fixture")
    }
}
