import SwiftUI

struct Pastille: View {
    let profil: Profil
    let taille: CGFloat

    var body: some View {
        Text(profil.initiale)
            .font(.manuscrite(taille * 0.5))
            .foregroundStyle(Color.white)
            .frame(width: taille, height: taille)
            .background(Color(uiColor: UIColor(hex: profil.couleur)), in: Circle())
            .accessibilityHidden(true)
    }
}

/// Premier écran : chacun touche son prénom.
struct ChoixProfil: View {
    @ObservedObject var famille: Famille
    let choisir: (Profil) -> Void

    @State private var enModification: Profil?
    @State private var modifier = false

    var body: some View {
        ScrollView {
            VStack(spacing: 40) {
                VStack(spacing: 6) {
                    Text("Carnet").font(.manuscrite(64, .largeTitle))
                    Text(famille.profils.isEmpty ? "Commençons par ton prénom." : "Qui dessine aujourd'hui ?")
                        .font(.title2)
                        .foregroundStyle(Couleurs.discret)
                }

                LazyVGrid(columns: [GridItem(.adaptive(minimum: 180), spacing: 24)], spacing: 28) {
                    ForEach(famille.profils) { profil in
                        Button { toucher(profil) } label: { carte(profil) }
                            .buttonStyle(.plain)
                    }
                    Button(action: ajouter) { carteAjout }
                        .buttonStyle(.plain)
                }

                if !famille.profils.isEmpty {
                    Button(modifier ? "Terminé" : "Modifier les profils") { modifier.toggle() }
                        .buttonStyle(BoutonSecondaire())
                }

                SauvegardeVue(famille: famille)
                if !famille.profils.isEmpty {
                    DemandesVue(famille: famille)
                    AjoutsVue(famille: famille)
                }
            }
            .foregroundStyle(Couleurs.graphite)
            .frame(maxWidth: 820)
            .padding(40)
            .frame(maxWidth: .infinity)
        }
        .background(Couleurs.table.ignoresSafeArea())
        .fullScreenCover(item: $enModification) { profil in
            FormulaireProfil(profil: profil, famille: famille)
        }
    }

    private func toucher(_ profil: Profil) {
        if modifier { enModification = profil } else { choisir(profil) }
    }

    private func ajouter() {
        let couleur = Profil.couleurs[famille.profils.count % Profil.couleurs.count]
        enModification = Profil(prenom: "", niveau: .enfants, couleur: couleur)
    }

    private func carte(_ profil: Profil) -> some View {
        VStack(spacing: 10) {
            Pastille(profil: profil, taille: 120)
            Text(profil.prenom).font(.title2.weight(.semibold))
            Text(modifier ? "Modifier" : profil.niveau.nom)
                .foregroundStyle(modifier ? Couleurs.terracotta : Couleurs.discret)
        }
        .frame(maxWidth: .infinity)
        .contentShape(Rectangle())
    }

    private var carteAjout: some View {
        VStack(spacing: 10) {
            Image(systemName: "plus")
                .font(.system(size: 44))
                .frame(width: 120, height: 120)
                .overlay(Circle().strokeBorder(Couleurs.graphite.opacity(0.4), lineWidth: 2))
            Text("Ajouter quelqu'un").font(.title3)
        }
        .frame(maxWidth: .infinity)
        .contentShape(Rectangle())
    }
}

struct FormulaireProfil: View {
    @State var profil: Profil
    @ObservedObject var famille: Famille

    @Environment(\.dismiss) private var fermer
    @State private var suppression = false
    @State private var clavierSecours = false
    @State private var demandeClavier = 0
    @State private var prenomSaisi = ""

    private var prenom: String { profil.prenom.trimmingCharacters(in: .whitespacesAndNewlines) }
    private var original: Profil? { famille.profils.first { $0.id == profil.id } }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                if suppression { confirmation } else { formulaire }
            }
            .foregroundStyle(Couleurs.graphite)
            .frame(maxWidth: 760)
            .padding(32)
            .frame(maxWidth: .infinity)
        }
        .background(Couleurs.table.ignoresSafeArea())
    }

    @ViewBuilder
    private var formulaire: some View {
        // En haut de l'écran, pour que le clavier ne cache pas les boutons.
        HStack(spacing: 14) {
            Button("Annuler") { fermer() }.buttonStyle(BoutonSecondaire())
            Spacer(minLength: 0)
            Button("Enregistrer", action: valider)
                .buttonStyle(BoutonPrincipal())
                .disabled(prenom.isEmpty)
                .opacity(prenom.isEmpty ? 0.4 : 1)
        }

        Text(original == nil ? "Nouveau profil" : "Modifier le profil").font(.manuscrite(34))

        champ($profil.prenom)

        Text("Niveau").font(.title3.weight(.semibold))
        Picker("Niveau", selection: $profil.niveau) {
            ForEach(Niveau.allCases) { niveau in
                Text(niveau.nom).tag(niveau)
            }
        }
        .pickerStyle(.segmented)

        Text("Couleur").font(.title3.weight(.semibold))
        HStack(spacing: 14) {
            ForEach(Profil.couleurs.indices, id: \.self) { i in
                boutonCouleur(i)
            }
        }

        if original != nil {
            Button("Supprimer ce profil") {
                prenomSaisi = ""
                suppression = true
            }
            .foregroundStyle(Couleurs.terracotta)
        }
    }

    /// Recopier le prénom évite qu'un enfant supprime un profil par erreur.
    @ViewBuilder
    private var confirmation: some View {
        Text("Supprimer ce profil ?").font(.manuscrite(34))
        Text("Tous ses dessins seront perdus. Pour confirmer, écrivez son prénom : \(original?.prenom ?? "")")
            .font(.title3)
        champ($prenomSaisi)
        HStack(spacing: 14) {
            Button("Garder") { suppression = false }.buttonStyle(BoutonSecondaire())
            Spacer(minLength: 0)
            Button("Supprimer", action: supprimer)
                .buttonStyle(BoutonPrincipal())
                .disabled(!prenomConfirme)
                .opacity(prenomConfirme ? 1 : 0.4)
        }
    }

    @ViewBuilder
    private func champ(_ texte: Binding<String>) -> some View {
        ChampPrenom(texte: texte, demande: demandeClavier) { clavierSecours = true }
            .frame(height: 44)
            .padding(12)
            .background(Couleurs.papier, in: RoundedRectangle(cornerRadius: 14))
        Button {
            clavierSecours = false
            demandeClavier += 1
        } label: {
            Label("Ouvrir le clavier de l'iPad", systemImage: "keyboard")
        }
        .buttonStyle(BoutonSecondaire())
        if clavierSecours {
            Text("Le clavier de l'iPad est resté fermé. Touchez le bouton ci-dessus avec le doigt plutôt qu'avec le Pencil, ou utilisez ces touches.")
                .foregroundStyle(Couleurs.discret)
            ClavierPrenom(texte: texte)
        }
    }

    private var prenomConfirme: Bool {
        guard let original else { return false }
        let saisi = prenomSaisi.trimmingCharacters(in: .whitespacesAndNewlines)
        return saisi.lowercased() == original.prenom.lowercased()
    }

    private func boutonCouleur(_ i: Int) -> some View {
        let couleur = Profil.couleurs[i]
        return Button { profil.couleur = couleur } label: {
            Circle()
                .fill(Color(uiColor: UIColor(hex: couleur)))
                .frame(width: 44, height: 44)
                .padding(5)
                .overlay(Circle().strokeBorder(
                    profil.couleur == couleur ? Couleurs.graphite : Color.clear, lineWidth: 3))
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Couleur \(i + 1)")
        .accessibilityAddTraits(profil.couleur == couleur ? .isSelected : [])
    }

    private func valider() {
        profil.prenom = String(prenom.prefix(Saisie.longueurMax))
        famille.enregistrer(profil)
        fermer()
    }

    private func supprimer() {
        guard let original, prenomConfirme else { return }
        famille.supprimer(original)
        fermer()
    }
}
