import SwiftUI

/// Editorial / Atelier — warm paper canvas, charcoal ink, one refined clay accent, serif display headers,
/// garments shown large on whitespace. Magazine feel, not SaaS template. Solid surfaces only (no glass).
enum Theme {
    static let canvas   = Color(hex: 0xF3F0E9)   // 暖象牙/纸
    static let surface  = Color(hex: 0xFBF9F4)    // 极淡卡(少用)
    static let elevated = Color(hex: 0xFFFFFF)
    static let textHi   = Color(hex: 0x1B1916)    // 炭黑 ink
    static let textMid  = Color(hex: 0x756E65)
    static let textLow  = Color(hex: 0xA8A096)
    static let accent   = Color(hex: 0xB85C44)    // 陶土 clay(精致暖,点缀用)
    static let accentSoft = Color(hex: 0xEFE4DC)
    static let ink      = Color(hex: 0x1B1916)    // 主按钮=炭黑(编辑感)
    static let sage     = Color(hex: 0x7A8B6F)
    static let hairline = Color(hex: 0x1B1916).opacity(0.10)

    static let success  = Color(hex: 0x5C7A55)
    static let warning  = Color(hex: 0xB07A35)

    static let cardRadius: CGFloat = 14
    static let heroRadius: CGFloat = 18

    /// Serif display — magazine headers. New York via .serif.
    static func serif(_ size: CGFloat, _ w: Font.Weight = .regular) -> Font { .system(size: size, weight: w, design: .serif) }
}

extension Color {
    init(hex: UInt, alpha: Double = 1) {
        self.init(.sRGB, red: Double((hex >> 16) & 0xff)/255, green: Double((hex >> 8) & 0xff)/255,
                  blue: Double(hex & 0xff)/255, opacity: alpha)
    }
}

/// Quiet editorial container — barely-there surface, hairline, almost no shadow. Use sparingly.
struct Card: ViewModifier {
    var surface: Color = Theme.surface
    var radius: CGFloat = Theme.cardRadius
    var padding: CGFloat = 16
    func body(content: Content) -> some View {
        content.padding(padding)
            .background(surface, in: RoundedRectangle(cornerRadius: radius, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: radius, style: .continuous).strokeBorder(Theme.hairline, lineWidth: 1))
    }
}
extension View {
    func card(_ s: Color = Theme.surface, radius: CGFloat = Theme.cardRadius, padding: CGFloat = 16) -> some View {
        modifier(Card(surface: s, radius: radius, padding: padding))
    }
    func screenBackground() -> some View { frame(maxWidth: .infinity, maxHeight: .infinity).background(Theme.canvas.ignoresSafeArea()) }
    /// Editorial section label — small, tracked, uppercase.
    func eyebrow() -> some View { font(.system(size: 11, weight: .semibold)).tracking(1.4).textCase(.uppercase).foregroundStyle(Theme.textLow) }
}

/// Charcoal pill — the editorial primary action.
struct PrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 16, weight: .semibold)).foregroundStyle(Theme.canvas)
            .frame(maxWidth: .infinity).frame(height: 54)
            .background(Theme.ink, in: Capsule())
            .opacity(configuration.isPressed ? 0.82 : 1).scaleEffect(configuration.isPressed ? 0.99 : 1)
            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: configuration.isPressed)
    }
}
struct SecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 15, weight: .semibold)).foregroundStyle(Theme.textHi)
            .frame(maxWidth: .infinity).frame(height: 50)
            .background(.clear, in: Capsule())
            .overlay(Capsule().strokeBorder(Theme.textHi.opacity(0.25), lineWidth: 1))
            .opacity(configuration.isPressed ? 0.7 : 1)
    }
}
