import SwiftUI

public protocol NavigationLinkStyle: ButtonStyle { }

extension View {
    public func navigationLinkStyle(_ style: some NavigationLinkStyle) -> some View {
        buttonStyle(style)
    }
}
