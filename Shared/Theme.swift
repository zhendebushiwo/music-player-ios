import SwiftUI

// MARK: - 主题模型

struct PlayerTheme: Identifiable, Equatable {
    let id: String
    let name: String
    let slogan: String
    let bgTopHex: String
    let bgBottomHex: String
    let accentHex: String
    let cardHex: String
    let primaryHex: String
    let secondaryHex: String
    let dark: Bool

    var bgTop: Color { Color(hex: bgTopHex) }
    var bgBottom: Color { Color(hex: bgBottomHex) }
    var accent: Color { Color(hex: accentHex) }
    var card: Color { Color(hex: cardHex) }
    var primary: Color { Color(hex: primaryHex) }
    var secondary: Color { Color(hex: secondaryHex) }

    var background: LinearGradient {
        LinearGradient(colors: [bgTop, bgBottom], startPoint: .top, endPoint: .bottom)
    }
}

enum ThemeCatalog {
    static let all: [PlayerTheme] = [
        PlayerTheme(id: "cloud", name: "云白玻璃", slogan: "干净通透 · 浅色玻璃",
                    bgTopHex: "#F3F6FC", bgBottomHex: "#E8EEF8", accentHex: "#3D6BFF",
                    cardHex: "#FFFFFF", primaryHex: "#1B2333", secondaryHex: "#6A7488", dark: false),
        PlayerTheme(id: "midnight", name: "暗夜黑金", slogan: "沉静高级 · 黑金夜色",
                    bgTopHex: "#101216", bgBottomHex: "#1E2128", accentHex: "#E8B45A",
                    cardHex: "#262A32", primaryHex: "#F2F2F2", secondaryHex: "#9AA1AD", dark: true),
        PlayerTheme(id: "ocean", name: "深海蓝", slogan: "深邃冷静 · 海浪蓝调",
                    bgTopHex: "#0B1E33", bgBottomHex: "#163C5F", accentHex: "#4FC3F7",
                    cardHex: "#1C3550", primaryHex: "#EAF3FB", secondaryHex: "#9DB9CC", dark: true),
        PlayerTheme(id: "rose", name: "蔷薇粉", slogan: "温柔甜美 · 蔷薇气息",
                    bgTopHex: "#FCEEF3", bgBottomHex: "#F6D6E2", accentHex: "#E56B97",
                    cardHex: "#FFFFFF", primaryHex: "#3A1E2A", secondaryHex: "#9A7283", dark: false),
        PlayerTheme(id: "forest", name: "森野绿", slogan: "自然舒缓 · 林间绿意",
                    bgTopHex: "#EDF4EC", bgBottomHex: "#D9E9D8", accentHex: "#3E8E63",
                    cardHex: "#FFFFFF", primaryHex: "#1C2B21", secondaryHex: "#667A6B", dark: false),
        PlayerTheme(id: "twilight", name: "暮光紫", slogan: "浪漫梦幻 · 紫夜暮光",
                    bgTopHex: "#251C38", bgBottomHex: "#3E2C5D", accentHex: "#B78CFF",
                    cardHex: "#35294E", primaryHex: "#F1EBFA", secondaryHex: "#A896C4", dark: true),
        PlayerTheme(id: "citrus", name: "蜜柑橙", slogan: "明快活力 · 橘子暖阳",
                    bgTopHex: "#FFF3E8", bgBottomHex: "#FBE2CC", accentHex: "#F28A3D",
                    cardHex: "#FFFFFF", primaryHex: "#3A2415", secondaryHex: "#9A7760", dark: false),
        PlayerTheme(id: "glacier", name: "冰川青", slogan: "清爽清冷 · 冰川光泽",
                    bgTopHex: "#E8F4F3", bgBottomHex: "#D4EBEA", accentHex: "#2FA8A0",
                    cardHex: "#FFFFFF", primaryHex: "#172B2B", secondaryHex: "#628281", dark: false),
        PlayerTheme(id: "noir", name: "炭黑猩红", slogan: "酷感利落 · 黑红撞色",
                    bgTopHex: "#120E10", bgBottomHex: "#241418", accentHex: "#F05252",
                    cardHex: "#2B1B1F", primaryHex: "#F6EEEE", secondaryHex: "#A98A8F", dark: true),
        PlayerTheme(id: "lavender", name: "薰衣草紫", slogan: "轻柔治愈 · 淡紫梦境",
                    bgTopHex: "#F1EEFB", bgBottomHex: "#E2DBF5", accentHex: "#8B74E8",
                    cardHex: "#FFFFFF", primaryHex: "#2A2340", secondaryHex: "#7C7396", dark: false)
    ]

    static func theme(id: String) -> PlayerTheme {
        all.first(where: { $0.id == id }) ?? all[0]
    }
}

final class ThemeStore: ObservableObject {
    @Published var selectedID: String {
        didSet { UserDefaults.standard.set(selectedID, forKey: "themeID") }
    }

    init() {
        selectedID = UserDefaults.standard.string(forKey: "themeID") ?? ThemeCatalog.all[0].id
    }

    var theme: PlayerTheme { ThemeCatalog.theme(id: selectedID) }
}

// MARK: - 颜色工具

extension Color {
    init(hex: String) {
        let h = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var v: UInt64 = 0
        Scanner(string: h).scanHexInt64(&v)
        let r, g, b: Double
        if h.count == 6 {
            r = Double((v & 0xFF0000) >> 16) / 255
            g = Double((v & 0x00FF00) >> 8) / 255
            b = Double(v & 0x0000FF) / 255
        } else {
            r = 1; g = 1; b = 1
        }
        self.init(.sRGB, red: r, green: g, blue: b, opacity: 1)
    }
}
