import SwiftUI

enum SkilletTheme {
    static let purpleDeep = Color(red: 0.114, green: 0.008, blue: 0.208)
    static let purpleRich = Color(red: 0.204, green: 0.102, blue: 0.400)
    static let purple = Color(red: 0.306, green: 0.165, blue: 0.518)
    static let purpleMedium = Color(red: 0.514, green: 0.431, blue: 0.667)
    static let purpleMist = Color(red: 0.894, green: 0.878, blue: 0.933)
    static let purpleCream = Color(red: 0.961, green: 0.945, blue: 0.980)
    static let purplePale = Color(red: 0.980, green: 0.969, blue: 0.996)
    static let labelMuted = Color(red: 0.443, green: 0.424, blue: 0.482)
    static let orangeFire = Color(red: 1.0, green: 0.580, blue: 0.200)
    static let success = Color(red: 0.290, green: 0.871, blue: 0.502)

    static let backgroundGradient = LinearGradient(
        colors: [purplePale, purpleCream],
        startPoint: .top,
        endPoint: .bottom
    )

    static let ctaGradient = LinearGradient(
        colors: [Color(red: 0.420, green: 0.247, blue: 0.627), purpleRich],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}
