import SwiftUI

extension View {
    public func ignoresAutomaticPadding(_ flag: Bool = true) -> some View {
        self._ignoresAutomaticPadding(flag)
    }
}
