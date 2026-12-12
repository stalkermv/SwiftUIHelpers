import SwiftUI

extension EnvironmentValues {
    public var lineHeightMultiple: CGFloat {
        get {
            self._lineHeightMultiple
        }
        set {
            self._lineHeightMultiple = newValue
        }
    }
}
