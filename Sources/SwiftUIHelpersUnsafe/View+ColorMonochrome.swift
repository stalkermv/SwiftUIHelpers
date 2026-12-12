import SwiftUI

extension View {
    public func colorMonochrome(
        _ color: Color,
        amount: Double = 1,
        bias: Double = 0
    ) -> some View {
        self._colorMonochrome(color, amount: amount, bias: bias)
    }
}
