// FontProvider relies on UITraitCollection/UIFontMetrics, which watchOS does not have.
#if !os(watchOS)
import SwiftUI

#if canImport(UIKit)
import UIKit
#else
import AppKit
#endif

struct ItalicModifier: StaticFontModifier {
    init() {}

    func modify(_ fontDescriptor: inout PlatformFontDescriptor) {
        #if canImport(UIKit)
        fontDescriptor = fontDescriptor.withSymbolicTraits(.traitItalic) ?? fontDescriptor
        #else
        fontDescriptor = fontDescriptor.withSymbolicTraits(.italic)
        #endif
    }
}
#endif
