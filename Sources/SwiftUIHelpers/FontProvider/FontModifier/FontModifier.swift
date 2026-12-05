// FontProvider relies on UITraitCollection/UIFontMetrics, which watchOS does not have.
#if !os(watchOS)
import SwiftUI

protocol FontModifier {
    func modify(_ fontDescriptor: inout PlatformFontDescriptor)
}
#endif
