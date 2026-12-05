// FontProvider relies on UITraitCollection/UIFontMetrics, which watchOS does not have.
#if !os(watchOS)
import SwiftUI

#if canImport(UIKit)
import UIKit
#else
import AppKit
#endif

struct StaticModifierProvider<M: StaticFontModifier>: FontProvider {
    var base: FontProvider

    func fontDescriptor(with traitCollection: PlatformTraitCollection?) -> PlatformFontDescriptor {
        var descriptor = base.fontDescriptor(with: traitCollection)
        M().modify(&descriptor)
        return descriptor
    }
}
#endif
