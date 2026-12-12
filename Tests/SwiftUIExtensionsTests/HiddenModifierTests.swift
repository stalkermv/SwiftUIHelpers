import SwiftUI
import Testing
@testable import SwiftUIExtensions

/// A red square, modified, followed by a blue square.
private struct Row: View {
    let isHidden: Bool
    let remove: Bool

    var body: some View {
        HStack(spacing: 0) {
            Color(red: 1, green: 0, blue: 0)
                .frame(width: 10, height: 10)
                .hidden(isHidden, remove: remove)
            Color(red: 0, green: 0, blue: 1)
                .frame(width: 10, height: 10)
        }
    }
}

@Suite("Hidden modifier rendering", .tags(.visibility))
@MainActor
struct HiddenModifierTests {
    @Test("A hidden view keeps its space unless it is removed", arguments: [
        (isHidden: false, remove: false, width: 20, first: "red"),
        (isHidden: false, remove: true, width: 20, first: "red"),
        (isHidden: true, remove: false, width: 20, first: "clear"),
        (isHidden: true, remove: true, width: 10, first: "blue"),
    ])
    func layoutAndDrawing(isHidden: Bool, remove: Bool, width: Int, first: String) throws {
        let rendering = try #require(Rendering(Row(isHidden: isHidden, remove: remove)))

        #expect(rendering.width == width)
        #expect(String(describing: rendering.color(x: 5, y: 5)) == first)
    }
}
