import SwiftUI

/// Bouton de la barre d'outils : montre le calque actif et ouvre la liste.
struct BoutonCalques: View {
    @ObservedObject var controleur: ControleurFeuille
    @State private var ouvert = false

    var body: some View {
        Button { ouvert = true } label: {
            VStack(spacing: 2) {
                Image(systemName: "square.3.layers.3d").font(.title2)
                Text(controleur.calque.nom).font(.footnote)
            }
            .foregroundStyle(controleur.calque == .trait ? Couleurs.graphite : Couleurs.terracotta)
            .frame(maxWidth: .infinity, minHeight: 50)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Calques. Calque actif : \(controleur.calque.nom)")
        .popover(isPresented: $ouvert) {
            ListeCalques(controleur: controleur) { ouvert = false }
        }
    }
}

private struct ListeCalques: View {
    @ObservedObject var controleur: ControleurFeuille
    let fermer: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Calques").font(.manuscrite(26))
            // Comme sur une pile de feuilles : le calque du dessus est en haut de la liste.
            ligne(.trait)
            ligne(.couleur)
            ligne(.construction)
        }
        .foregroundStyle(Couleurs.graphite)
        .padding(18)
        .frame(width: 380)
        .background(Couleurs.papier)
    }

    private func ligne(_ calque: Calque) -> some View {
        let actif = controleur.calque == calque
        let visible = controleur.visibles[calque.rawValue]
        return HStack(spacing: 8) {
            Button {
                controleur.activer(calque)
                fermer()
            } label: {
                VStack(alignment: .leading, spacing: 2) {
                    Text(calque.nom).font(.title3.weight(.semibold))
                    Text(calque.explication)
                        .font(.callout)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .foregroundStyle(actif ? Color.white : Couleurs.graphite)
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(actif ? Couleurs.terracotta : Couleurs.table, in: RoundedRectangle(cornerRadius: 14))
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityAddTraits(actif ? .isSelected : [])
            BoutonOutil(symbole: visible ? "eye" : "eye.slash",
                        nom: visible ? "Cacher \(calque.nom)" : "Montrer \(calque.nom)", taille: 52) {
                controleur.basculerVisibilite(calque)
            }
        }
    }
}

/// Les calques situés sous ou sur le calque actif, en images fixes.
struct ApercuCalques: View {
    @ObservedObject var controleur: ControleurFeuille
    let dessus: Bool

    var body: some View {
        ZStack {
            ForEach(Calque.allCases) { calque in
                if estDuBonCote(calque), controleur.visibles[calque.rawValue],
                   let image = controleur.apercus[calque] {
                    Image(uiImage: image).resizable().opacity(calque.opacite)
                }
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private func estDuBonCote(_ calque: Calque) -> Bool {
        let actif = controleur.calque.rawValue
        return dessus ? calque.rawValue > actif : calque.rawValue < actif
    }
}
