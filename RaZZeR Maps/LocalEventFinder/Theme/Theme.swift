import SwiftUI

struct AppTheme {
    static let primary = Color.limeGreen
    static let secondary = Color.limeGreenDark
    static let gradient = LinearGradient(colors: [primary, secondary.opacity(0.9)], startPoint: .topLeading, endPoint: .bottomTrailing)
}

extension Color {
    // Lime Green palette
    // #32CD32 for primary
    static let limeGreen = Color(red: 0.196, green: 0.804, blue: 0.196)
    // Darker supportive tone
    static let limeGreenDark = Color(red: 0.10, green: 0.55, blue: 0.10)
}
