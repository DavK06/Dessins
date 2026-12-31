import SwiftUI

/// Clavier de secours, affiché si celui de l'iPad ne s'ouvre pas.
struct ClavierPrenom: View {
    @Binding var texte: String
    var phrase = false

    var body: some View {
        VStack(spacing: 8) {
            ForEach(Saisie.rangees.indices, id: \.self) { i in
                rangee(i)
            }
        }
        .frame(maxWidth: 680)
        .frame(maxWidth: .infinity)
    }

    private func rangee(_ i: Int) -> some View {
        HStack(spacing: 8) {
            ForEach(Saisie.rangees[i], id: \.self) { lettre in
                touche(lettre, nom: lettre) { texte = Saisie.ajouter(lettre, a: texte, phrase: phrase) }
            }
            if i == Saisie.rangees.count - 1 {
                touche("espace", nom: "Espace") { texte = Saisie.ajouter(" ", a: texte, phrase: phrase) }
                touche("⌫", nom: "Effacer la dernière lettre") { texte = String(texte.dropLast()) }
            }
        }
    }

    private func touche(_ libelle: String, nom: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(libelle)
                .font(.title3)
                .frame(maxWidth: .infinity, minHeight: 50)
                .foregroundStyle(Couleurs.graphite)
                .background(Couleurs.papier, in: RoundedRectangle(cornerRadius: 10))
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(nom)
    }
}
