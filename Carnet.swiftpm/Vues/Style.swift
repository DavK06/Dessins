import SwiftUI

enum Couleurs {
    static let papierHex: UInt32 = 0xFFFDF7
    static let papier = Color(uiColor: UIColor(hex: papierHex))
    static let table = Color(uiColor: UIColor(hex: 0xF1E8D8))
    static let graphite = Color(uiColor: UIColor(hex: 0x33302E))
    static let discret = Color(uiColor: UIColor(hex: 0x6B645D))
    static let terracotta = Color(uiColor: UIColor(hex: 0xA94A2C))
    static let sauge = Color(uiColor: UIColor(hex: 0x3F7550))
}

extension Font {
    /// Police manuscrite fournie avec iPadOS, réservée aux titres.
    static func manuscrite(_ taille: CGFloat, _ style: Font.TextStyle = .title) -> Font {
        .custom("Noteworthy-Bold", size: taille, relativeTo: style)
    }
}

/// Bouton principal, terracotta.
struct BoutonPrincipal: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.title3.weight(.semibold))
            .foregroundStyle(Color.white)
            .padding(.horizontal, 28)
            .frame(minHeight: 56)
            .background(Couleurs.terracotta, in: Capsule())
            .opacity(configuration.isPressed ? 0.75 : 1)
    }
}

/// Bouton secondaire, simple contour au crayon.
struct BoutonSecondaire: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.title3)
            .foregroundStyle(Couleurs.graphite)
            .padding(.horizontal, 22)
            .frame(minHeight: 56)
            .overlay(Capsule().strokeBorder(Couleurs.graphite.opacity(0.4), lineWidth: 1.5))
            .contentShape(Capsule())
            .opacity(configuration.isPressed ? 0.5 : 1)
    }
}

/// Titre, consigne et lecture à voix haute, communs aux leçons et aux cours.
struct Entete: View {
    let titre: String
    let consigne: String
    let quitter: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            BoutonOutil(symbole: "xmark", nom: "Quitter", taille: 52, action: quitter)
            VStack(alignment: .leading, spacing: 4) {
                Text(titre).font(.manuscrite(30))
                Text(consigne)
                    .font(.title3)
                    .foregroundStyle(Couleurs.discret)
                    .fixedSize(horizontal: false, vertical: true)
                    // Place pour deux lignes : la feuille ne change pas de taille quand le texte change.
                    .frame(minHeight: 52, alignment: .topLeading)
            }
            Spacer(minLength: 0)
            BoutonOutil(symbole: "speaker.wave.2", nom: "Écouter la consigne", taille: 52) {
                Voix.partagee.lire(consigne)
            }
        }
        .foregroundStyle(Couleurs.graphite)
    }
}

/// Dessine une forme de la page logique à la taille de la vue.
struct TraceForme: Shape {
    let forme: Forme

    func path(in rect: CGRect) -> Path {
        let echelle = rect.width / Page.taille.width
        var chemin = Path()
        chemin.addLines(forme.points.map {
            CGPoint(x: rect.minX + $0.x * echelle, y: rect.minY + $0.y * echelle)
        })
        return chemin
    }
}

/// Formes qui se tracent d'elles-mêmes pour montrer le geste.
struct GesteAnime: View {
    let formes: [Forme]
    var enBoucle = false
    var couleur = Couleurs.terracotta
    var largeur: CGFloat = 4

    @State private var progression: CGFloat = 0
    @Environment(\.accessibilityReduceMotion) private var reduireAnimations

    var body: some View {
        ZStack {
            ForEach(formes.indices, id: \.self) { i in
                TraceForme(forme: formes[i])
                    .trim(from: 0, to: progression)
                    .stroke(couleur, style: StrokeStyle(lineWidth: largeur, lineCap: .round, lineJoin: .round))
            }
        }
        .onAppear {
            guard !reduireAnimations else {
                progression = 1
                return
            }
            let geste = Animation.easeInOut(duration: 1.8)
            withAnimation(enBoucle ? geste.delay(0.6).repeatForever(autoreverses: false) : geste) {
                progression = 1
            }
        }
    }
}
