#if canImport(UIKit)
import SwiftUI

extension UIFontDescriptor.SystemDesign {
    public init(_ design: Font.Design) {
        switch design {
        case .default:
            self = .default
        case .serif:
            self = .serif
        case .rounded:
            self = .rounded
        case .monospaced:
            self = .monospaced
        @unknown default:
            self = .default
        }
    }
}
#endif
