//
//  DesignSystem.swift
//  NFC_ADS
//
//  Fixed implementation for SwiftUI (fonts, colors, button style).
//

import SwiftUI

// MARK: - Hex colour helper
extension Color {
    init(hex: String) {
        var hex = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        if hex.hasPrefix("#") { hex.removeFirst() }
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let r = Double((int >> 16) & 0xFF) / 255.0
        let g = Double((int >> 8) & 0xFF) / 255.0
        let b = Double(int & 0xFF) / 255.0
        self.init(red: r, green: g, blue: b)
    }
}

// MARK: - Colours (tokens.css → :root)
extension Color {
    // Brand
    static let corMarca       = Color(hex: "#CC141D")
    static let corMarcaForte = Color(hex: "#9B0B2A")
    // Support / info
    static let corApoio      = Color(hex: "#05547F")
    // Text
    static let corTexto      = Color(hex: "#2B2324")
    static let corTextoSec   = Color(hex: "#6B5F60")
    // Surface / background
    static let corSuperficie = Color(hex: "#FFFFFF")
    static let corFundo      = Color(hex: "#FAF7F7")
    // States
    static let corSucesso       = Color(hex: "#1E7A3C")
    static let corSucessoFundo  = Color(hex: "#E3F3E8")
    static let corErro          = Color(hex: "#CC141D")
    static let corErroFundo     = Color(hex: "#FBEDEE")
    static let corEspera        = Color(hex: "#8A5A00")
    static let corEsperaFundo   = Color(hex: "#FBF0D9")
}

// MARK: - Typography (tokens.css → size tokens)
struct DesignTypography {
    // Title sizes (pt) – based on the rem values in tokens.css (1rem ≈ 16 pt)
    static let tituloXS: CGFloat = 24   // 1.5 rem
    static let tituloSM: CGFloat = 27   // ~1.6875 rem
    static let tituloMD: CGFloat = 36   // 2.25 rem
    static let tituloLG: CGFloat = 48   // 3 rem
    static let tituloXL: CGFloat = 60   // 3.75 rem
    // Body / UI text sizes
    static let textoXS: CGFloat = 12   // 0.75 rem
    static let textoSM: CGFloat = 13   // 0.8125 rem
    static let textoMD: CGFloat = 14   // 0.875 rem
    static let textoLG: CGFloat = 16   // 1 rem
}

extension Font {
    static func titulo(_ size: CGFloat) -> Font {
        Font.custom("Source Serif 4", size: size)
    }
    static func ui(_ size: CGFloat) -> Font {
        Font.custom("Roboto", size: size)
    }
}

// MARK: - Botão estilizado da marca
struct BrandButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.ui(DesignTypography.textoMD))
            .foregroundColor(.white)
            .padding(.vertical, 10)
            .padding(.horizontal, 20)
            .background(configuration.isPressed ? Color.corMarcaForte : Color.corMarca)
            .cornerRadius(8)
            .scaleEffect(configuration.isPressed ? 0.97 : 1.0)
    }
}
