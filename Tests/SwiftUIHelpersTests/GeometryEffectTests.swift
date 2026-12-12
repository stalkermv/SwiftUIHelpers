import SwiftUI
import Testing
@testable import SwiftUIHelpers

private struct Snapshot: Equatable {
    var size: CGSize
    var local: CGRect
    var global: CGRect
    var named: CGRect
}

@MainActor
private final class Seen {
    var snapshots: [Snapshot] = []
    var frames: [String: CGRect] = [:]
}

/// Records where it was placed inside the "stage" coordinate space.
private struct Marker: View {
    let name: String
    let side: CGFloat
    let seen: Seen

    var body: some View {
        Color.clear
            .frame(width: side, height: side)
            .overlay {
                GeometryReader { proxy in
                    let _ = seen.frames[name] = proxy.frame(in: .named("stage"))
                    Color.clear
                }
            }
    }
}

@Suite("Geometry effect layer")
@MainActor
struct GeometryEffectTests {
    private let seen = Seen()

    private func render(_ view: some View) {
        _ = ImageRenderer(content: view).cgImage
    }

    @Test("The effect receives the geometry of the view it replaces")
    func geometry() throws {
        let seen = seen
        render(
            Color.red
                .frame(width: 40, height: 20)
                .geometryEffectLayer { content, proxy in
                    let _ = seen.snapshots.append(Snapshot(
                        size: proxy.size,
                        local: proxy.frame(in: .local),
                        global: proxy.frame(in: .global),
                        named: proxy.frame(in: .named("stage"))
                    ))
                    content
                }
                .padding(EdgeInsets(top: 6, leading: 10, bottom: 0, trailing: 0))
                .coordinateSpace(.named("stage"))
        )

        let snapshot = try #require(seen.snapshots.last)
        #expect(snapshot.size == CGSize(width: 40, height: 20))
        #expect(snapshot.local == CGRect(x: 0, y: 0, width: 40, height: 20))
        #expect(snapshot.global.size == snapshot.size)
        #expect(snapshot.named == CGRect(x: 10, y: 6, width: 40, height: 20))
    }

    @Test("Effect views are centred on the original and do not change its layout")
    func placement() {
        let seen = seen
        render(
            HStack(spacing: 0) {
                Color.red
                    .frame(width: 40, height: 20)
                    .geometryEffectLayer { _, _ in
                        Marker(name: "small", side: 10, seen: seen)
                        Marker(name: "large", side: 60, seen: seen)
                    }
                Marker(name: "next", side: 20, seen: seen)
            }
            .coordinateSpace(.named("stage"))
        )

        #expect(seen.frames["small"] == CGRect(x: 15, y: 5, width: 10, height: 10))
        #expect(seen.frames["large"] == CGRect(x: -10, y: -20, width: 60, height: 60))
        #expect(seen.frames["next"] == CGRect(x: 40, y: 0, width: 20, height: 20))
    }
}
