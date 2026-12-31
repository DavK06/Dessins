import SwiftUI

/// Les profils de la famille, enregistrés sur l'iPad.
@MainActor
final class Famille: ObservableObject {
    let rangement = Rangement(racine: URL.documentsDirectory)
    @Published private(set) var profils: [Profil]
    @Published var erreur: String?

    init() {
        profils = rangement.lireProfils()
    }

    func enregistrer(_ profil: Profil) {
        let premier = profils.isEmpty
        if let i = profils.firstIndex(where: { $0.id == profil.id }) {
            profils[i] = profil
        } else {
            profils.append(profil)
        }
        do {
            try rangement.ecrireProfils(profils)
            if premier { try rangement.adopterAnciensDessins(pour: profil) }
        } catch {
            erreur = "L'enregistrement n'a pas fonctionné. Vérifiez l'espace libre de l'iPad."
        }
    }

    func terminer(_ cours: Cours, par id: String) {
        guard var profil = profils.first(where: { $0.id == id }),
              !profil.coursTermines.contains(cours.id) else { return }
        profil.coursTermines.append(cours.id)
        enregistrer(profil)
    }

    func supprimer(_ profil: Profil) {
        do {
            try rangement.supprimerDossier(de: profil)
            profils.removeAll { $0.id == profil.id }
            try rangement.ecrireProfils(profils)
        } catch {
            erreur = "La suppression n'a pas fonctionné. Réessayez."
        }
    }
}
