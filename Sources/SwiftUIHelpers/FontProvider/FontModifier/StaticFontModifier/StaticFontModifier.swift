// FontProvider relies on UITraitCollection/UIFontMetrics, which watchOS does not have.
#if !os(watchOS)
protocol StaticFontModifier: FontModifier {
    init()
}
#endif
