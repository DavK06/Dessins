import SwiftUI
import UniformTypeIdentifiers

/// Ajouter des modèles reçus dans un fichier, et les retirer.
struct AjoutsVue: View {
    @ObservedObject var famille: Famille
    @State private var choix = false
    @State private var aRetirer: ModeleAjoute?
    @State private var confirmer = false

    var body: some View {
        VStack(spacing: 12) {
            Label("Ajouter des modèles", systemImage: "square.and.arrow.down")
                .font(.title3.weight(.semibold))
                .foregroundStyle(Couleurs.graphite)
            Text(famille.annonceAjout ?? "Ouvrez un fichier de modèles Carnet : ses dessins rejoindront la bibliothèque de toute la famille.")
                .foregroundStyle(famille.annonceAjout == nil ? Couleurs.discret : Couleurs.sauge)
                .fixedSize(horizontal: false, vertical: true)
            ForEach(famille.ajouts) { modele in
                ligne(modele)
            }
            Button("Choisir le fichier") { choix = true }
                .buttonStyle(BoutonSecondaire())
        }
        .padding(20)
        .frame(maxWidth: 620)
        .background(Couleurs.papier, in: RoundedRectangle(cornerRadius: 20))
        .fileImporter(isPresented: $choix, allowedContentTypes: [.json]) { resultat in
            if case let .success(url) = resultat { famille.ajouterModeles(url) }
        }
        .alert("Retirer ce modèle ?", isPresented: $confirmer) {
            Button("Retirer", role: .destructive) {
                if let modele = aRetirer { famille.retirerModele(modele) }
            }
            Button("Garder", role: .cancel) {}
        } message: {
            Text("Les dessins déjà faits restent dans les carnets.")
        }
    }

    private func ligne(_ modele: ModeleAjoute) -> some View {
        HStack(spacing: 8) {
            Text(modele.titre).font(.title3)
            Text(Niveau(rawValue: modele.niveau)?.nom ?? "").foregroundStyle(Couleurs.discret)
            Spacer(minLength: 0)
            BoutonOutil(symbole: "trash", nom: "Retirer \(modele.titre)", taille: 44) {
                aRetirer = modele
                confirmer = true
            }
        }
        .foregroundStyle(Couleurs.graphite)
    }
}
