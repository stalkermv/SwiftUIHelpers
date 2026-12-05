import SwiftUI

/// A modifier that applies a custom effect to a view based on its geometry.
///
/// This struct captures the essence of a geometry-based visual effect, allowing you to encapsulate complex view transformations that depend on the view's geometric properties.
/// It's the backbone of the `geometryEffect` modifier, providing the functionality to apply the effect.
///
/// - Parameter effect: The closure that encapsulates the custom effect, taking a snapshot of the view and its geometry as inputs, and producing a transformed view.
public struct GeometryEffectView<Root: View, Content: View>: View {
    var root: Root
    var content: @MainActor (Root, GeometryEffectProxy) -> Content

    public init(
        root: Root,
        @ViewBuilder content: @MainActor @escaping (Root, GeometryEffectProxy) -> Content
    ) {
        self.root = root
        self.content = content
    }

    public var body: some View {
        root
            .hidden()
            .overlay {
                // The effect runs inside the reader, where its proxy is valid.
                GeometryReader { geometry in
                    ZStack {
                        content(root, GeometryEffectProxy(geometry))
                    }
                    .frame(width: geometry.size.width, height: geometry.size.height)
                }
            }
    }
}

/// The geometry of the view an effect is applied to.
///
/// The size, the safe area insets and the local and global frames are captured
/// when the value is created. A frame in a named coordinate space is read from
/// SwiftUI when asked for, so ask while the effect is being evaluated.
@MainActor public struct GeometryEffectProxy: Equatable, Sendable {
    // `GeometryProxy` is not `Sendable`; it is stored by the nonisolated
    // initializer and only read by the main actor members below.
    private nonisolated(unsafe) let geometry: GeometryProxy
    private let localFrame: CGRect
    private let globalFrame: CGRect

    public let size: CGSize
    public let safeAreaInsets: EdgeInsets

    public nonisolated init(_ geometry: GeometryProxy) {
        self.geometry = geometry
        localFrame = geometry.frame(in: .local)
        globalFrame = geometry.frame(in: .global)
        size = geometry.size
        safeAreaInsets = geometry.safeAreaInsets
    }

    /// Two values are equal when they captured the same geometry. Frames in
    /// named coordinate spaces are not compared.
    public nonisolated static func == (lhs: GeometryEffectProxy, rhs: GeometryEffectProxy) -> Bool {
        lhs.localFrame == rhs.localFrame
            && lhs.globalFrame == rhs.globalFrame
            && lhs.safeAreaInsets == rhs.safeAreaInsets
    }

    public func _frame(in coordinateSpace: CoordinateSpace) -> CGRect? {
        switch coordinateSpace {
        case .local:
            localFrame
        case .global:
            globalFrame
        case .named:
            geometry.frame(in: coordinateSpace)
        default:
            nil
        }
    }

    public func frame(in coordinateSpace: CoordinateSpace) -> CGRect {
        _frame(in: coordinateSpace) ?? .zero
    }
}
