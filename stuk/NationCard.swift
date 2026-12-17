import SwiftUI
import CoreText

private enum CardTypography {
    private static let registerFont: Void = {
        guard let url = Bundle.main.url(forResource: "Poppins-Medium", withExtension: "ttf", subdirectory: "Fonts") else {
            assertionFailure("The card font is missing from the app bundle")
            return
        }
        CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
    }()

    static func font(size: CGFloat) -> Font {
        _ = registerFont
        return .custom("Poppins-Medium", fixedSize: size)
    }
}

struct NationCard: View {
    @ObservedObject private var profile = Shared.shared
    var isFake: Bool = true
    @Binding var circle: Int

    var body: some View {
        Image(isFake ? backImage : frontImage)
            .resizable()
            .frame(width: isFake ? 378 : 376, height: (isFake ? 378 : 376) * 1.6)
            .accessibilityIdentifier(profile.isHost ? "card.artwork.host" : "card.artwork.custom")
            .overlay(alignment: .topLeading) {
                if isFake {
                    cardDetails
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 10))
            .frame(width: 378, height: 378 * 1.6)
            .shadow(radius: 1)
    }

    private var cardDetails: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(profile.isHost ? Shared.hostName : profile.name)
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityIdentifier("card.name")
            Text(profile.isHost ? Shared.hostPersonNbr : profile.personNbr)
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityIdentifier("card.personNbr")
        }
        .font(CardTypography.font(size: 14))
        .foregroundStyle(.black)
        .lineLimit(1)
        .minimumScaleFactor(0.65)
        .frame(width: 250, alignment: .leading)
        .rotationEffect(.degrees(90), anchor: .topLeading)
        .offset(x: circle == 1 ? 100 : 162, y: textLeadingEdge)
    }

    private var textLeadingEdge: CGFloat {
        // The printed lines on all three templates start 36 points from this edge.
        // Text uses a leading-aligned frame, so its origin never depends on name length.
        if profile.autoAlignCardText { return 36 }
        return circle == 1 ? profile.firstPadding - 16 : 36 + profile.secondPadding
    }

    private var frontImage: String {
        switch circle {
        case 2: return "nationcard_back"
        case 3: return "studentlundcard_back"
        default: return "malmocard"
        }
    }

    private var backImage: String {
        switch circle {
        case 2: return "nationcard_editable"
        case 3: return "studentlundcard_editable"
        default: return "malmocard_editable"
        }
    }
}

#Preview {
    NationCard(isFake: true, circle: .constant(2))
}
