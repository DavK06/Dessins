import SwiftUI

/// Chacun note ici les modèles qu'il aimerait dessiner, et voit ceux qui sont arrivés.
struct EnviesVue: View {
    let profil: Profil
    @ObservedObject var famille: Famille
    let ouvrir: (ModeleDessin) -> Void
    let quitter: () -> Void

    @State private var enSaisie = false
    @State private var sujet = ""
    @State private var niveau: Niveau
    @State private var demandeClavier = 0
    @State private var clavierSecours = false

    init(profil: Profil, famille: Famille, ouvrir: @escaping (ModeleDessin) -> Void, quitter: @escaping () -> Void) {
        self.profil = profil
        self.famille = famille
        self.ouvrir = ouvrir
        self.quitter = quitter
        _niveau = State(initialValue: profil.niveau)
    }

    private var miennes: [Envie] { famille.envies.filter { $0.profil == profil.id } }
    private var vide: Bool { Envie.nettoyer(sujet).isEmpty }

    var body: some View {
        VStack(spacing: 18) {
            Entete(titre: "Mes envies de dessins",
                   consigne: "Note ce que tu aimerais dessiner. Un adulte enverra ta demande, et le modèle arrivera ici.",
                   quitter: quitter)
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    if enSaisie { formulaire } else { boutonNouvelle }
                    ForEach(miennes) { envie in
                        carte(envie)
                    }
                }
                .frame(maxWidth: 760)
                .padding(8)
                .frame(maxWidth: .infinity)
            }
        }
        .foregroundStyle(Couleurs.graphite)
        .padding(18)
        .background(Couleurs.table.ignoresSafeArea())
        .onDisappear { Voix.partagee.taire() }
    }

    private var boutonNouvelle: some View {
        Button {
            sujet = ""
            clavierSecours = false
            enSaisie = true
        } label: {
            Label("Nouvelle envie", systemImage: "plus")
        }
        .buttonStyle(BoutonPrincipal())
    }

    @ViewBuilder
    private var formulaire: some View {
        HStack(spacing: 14) {
            Button("Annuler") { enSaisie = false }.buttonStyle(BoutonSecondaire())
            Spacer(minLength: 0)
            Button("Ajouter", action: ajouter)
                .buttonStyle(BoutonPrincipal())
                .disabled(vide)
                .opacity(vide ? 0.4 : 1)
        }
        ChampPrenom(texte: $sujet, invite: "Un château fort avec un dragon", phrase: true,
                    demande: demandeClavier) { clavierSecours = true }
            .frame(height: 44)
            .padding(12)
            .background(Couleurs.papier, in: RoundedRectangle(cornerRadius: 14))
        Picker("Niveau", selection: $niveau) {
            ForEach(Niveau.allCases) { n in
                Text(n.nom).tag(n)
            }
        }
        .pickerStyle(.segmented)
        Button {
            clavierSecours = false
            demandeClavier += 1
        } label: {
            Label("Ouvrir le clavier de l'iPad", systemImage: "keyboard")
        }
        .buttonStyle(BoutonSecondaire())
        if clavierSecours { ClavierPrenom(texte: $sujet, phrase: true) }
    }

    private func carte(_ envie: Envie) -> some View {
        let arrives = famille.reponses(a: envie)
        return VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(envie.sujet).font(.title3.weight(.semibold))
                    Text(etat(envie, arrives: !arrives.isEmpty))
                        .foregroundStyle(arrives.isEmpty ? Couleurs.discret : Couleurs.sauge)
                }
                Spacer(minLength: 0)
                BoutonOutil(symbole: "trash", nom: "Retirer \(envie.sujet)", taille: 44) {
                    famille.retirerEnvie(envie)
                }
            }
            ForEach(arrives) { modele in
                Button { ouvrir(modele) } label: {
                    Label("Dessiner : \(modele.titre)", systemImage: "pencil")
                }
                .buttonStyle(BoutonSecondaire())
            }
        }
        .padding(18)
        .background(Couleurs.papier, in: RoundedRectangle(cornerRadius: 18))
    }

    private func etat(_ envie: Envie, arrives: Bool) -> String {
        if arrives { return "Ton modèle est arrivé !" }
        return envie.copiee ? "Demande préparée, le modèle arrivera bientôt." : "Notée. Un adulte peut envoyer la demande."
    }

    private func ajouter() {
        famille.noterEnvie(sujet, niveau: niveau, par: profil)
        enSaisie = false
    }
}

/// Pour les parents : toutes les envies en attente, à copier en une fois.
struct DemandesVue: View {
    @ObservedObject var famille: Famille
    @State private var copie = false

    private var attente: [Envie] { famille.envies.filter { famille.reponses(a: $0).isEmpty } }
    private var nouvelles: [Envie] { attente.filter { !$0.copiee } }

    var body: some View {
        VStack(spacing: 12) {
            Label("Demander de nouveaux modèles", systemImage: "lightbulb")
                .font(.title3.weight(.semibold))
                .foregroundStyle(Couleurs.graphite)
            Text(detail)
                .foregroundStyle(copie ? Couleurs.sauge : Couleurs.discret)
                .fixedSize(horizontal: false, vertical: true)
            ForEach(attente) { envie in
                ligne(envie)
            }
            if !attente.isEmpty {
                Button(nouvelles.isEmpty ? "Copier de nouveau" : "Copier la demande", action: copier)
                    .buttonStyle(BoutonSecondaire())
            }
        }
        .padding(20)
        .frame(maxWidth: 620)
        .background(Couleurs.papier, in: RoundedRectangle(cornerRadius: 20))
    }

    private var detail: String {
        if copie { return "Demande copiée. Collez-la dans votre conversation avec Claude, qui vous enverra le fichier à ajouter." }
        if attente.isEmpty { return "Chacun note ses envies dans Modèles, avec « Demander un modèle ». Elles apparaîtront ici." }
        return "Copiez la demande, puis collez-la dans votre conversation avec Claude. Les prénoms n'y figurent pas."
    }

    private func ligne(_ envie: Envie) -> some View {
        HStack(spacing: 8) {
            VStack(alignment: .leading, spacing: 2) {
                Text(envie.sujet).font(.title3)
                Text(precision(envie)).foregroundStyle(Couleurs.discret)
            }
            Spacer(minLength: 0)
            BoutonOutil(symbole: "trash", nom: "Retirer \(envie.sujet)", taille: 44) {
                famille.retirerEnvie(envie)
            }
        }
        .foregroundStyle(Couleurs.graphite)
    }

    private func precision(_ envie: Envie) -> String {
        let prenom = famille.profils.first { $0.id == envie.profil }?.prenom ?? ""
        let suite = envie.copiee ? " · déjà copiée" : ""
        return prenom + " · " + envie.niveau.nom + suite
    }

    private func copier() {
        let choix = nouvelles.isEmpty ? attente : nouvelles
        UIPasteboard.general.string = Envie.demande(choix)
        famille.marquerCopiees(choix)
        copie = true
    }
}
