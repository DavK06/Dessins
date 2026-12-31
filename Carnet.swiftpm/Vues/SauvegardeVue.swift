import SwiftUI
import UniformTypeIdentifiers

/// Choix du dossier de sauvegarde et état de la dernière copie.
struct SauvegardeVue: View {
    @ObservedObject var famille: Famille
    @State private var choix = false

    var body: some View {
        VStack(spacing: 12) {
            Label(titre, systemImage: famille.sauvegardeEnEchec ? "exclamationmark.triangle" : "externaldrive")
                .font(.title3.weight(.semibold))
                .foregroundStyle(famille.sauvegardeEnEchec ? Couleurs.terracotta : Couleurs.graphite)
            Text(detail)
                .foregroundStyle(Couleurs.discret)
                .fixedSize(horizontal: false, vertical: true)
            if let date = famille.derniereSauvegarde {
                HStack(spacing: 4) {
                    Text("Dernière sauvegarde à")
                    Text(date, style: .time)
                }
                .foregroundStyle(Couleurs.sauge)
            }
            Button(famille.nomDossier == nil ? "Choisir le dossier" : "Changer de dossier") { choix = true }
                .buttonStyle(BoutonSecondaire())
        }
        .padding(20)
        .frame(maxWidth: 620)
        .background(Couleurs.papier, in: RoundedRectangle(cornerRadius: 20))
        .fileImporter(isPresented: $choix, allowedContentTypes: [.folder]) { resultat in
            if case let .success(url) = resultat { famille.choisirDossier(url) }
        }
    }

    private var titre: String {
        if famille.sauvegardeEnEchec { return "La sauvegarde ne fonctionne plus" }
        if let nom = famille.nomDossier { return "Sauvegarde automatique : \(nom)" }
        return famille.profils.isEmpty ? "Retrouver vos dessins" : "Protéger vos dessins"
    }

    private var detail: String {
        if famille.sauvegardeEnEchec { return "Choisissez de nouveau le dossier pour ne rien perdre." }
        if famille.nomDossier != nil { return "Après une mise à jour, choisissez ce même dossier pour tout retrouver." }
        if famille.profils.isEmpty { return "Si vous avez déjà une sauvegarde, choisissez son dossier : profils et dessins reviendront." }
        return "Choisissez un dossier dans Fichiers. Profils et dessins y seront copiés automatiquement."
    }
}
