import SwiftUI
import Testing
@testable import SwiftUIHelpers

@MainActor
private final class Seen {
    var limits: [Int?] = []
}

private struct Reader: View {
    @EnvironmentOrValue var limit: Int?
    let seen: Seen

    var body: some View {
        let _ = seen.limits.append(limit)
        Color.clear.frame(width: 1, height: 1)
    }
}

@Suite("EnvironmentOrValue in a view", .tags(.dynamicProperties))
@MainActor
struct EnvironmentOrValueRenderingTests {
    private let seen = Seen()

    private func render(_ source: EnvironmentOrValue<Int?>) {
        let view = Reader(limit: source, seen: seen).environment(\.lineLimit, 3)
        _ = ImageRenderer(content: view).cgImage
    }

    @Test("A key path reads the injected environment")
    func keyPathReadsEnvironment() throws {
        render(EnvironmentOrValue(\.lineLimit))

        #expect(try #require(seen.limits.last) == 3)
    }

    @Test("An explicit value wins over the environment", arguments: [Int?(7), Int?.none])
    func explicitValue(value: Int?) throws {
        render(EnvironmentOrValue(value))

        #expect(try #require(seen.limits.last) == value)
    }

    @Test("An assigned value replaces the environment one")
    func assignedValue() throws {
        var source = EnvironmentOrValue(\.lineLimit)
        source.wrappedValue = 9

        render(source)

        #expect(try #require(seen.limits.last) == 9)
    }
}
