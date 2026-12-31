import SwiftUI

/// Les profils de la famille, enregistrés sur l'iPad et sauvegardés dans un dossier de Fichiers.
@MainActor
final class Famille: ObservableObject {
    let rangement = Rangement(racine: URL.documentsDirectory)
    @Published private(set) var profils: [Profil]
    @Published var erreur: String?
    @Published private(set) var nomDossier: String?
    @Published private(set) var derniereSauvegarde: Date?
    @Published private(set) var sauvegardeEnEchec = false

    private static let cleDossier = "dossierSauvegarde"
    private var dossier: URL?
    private var sauvegardePrevue: Task<Void, Never>?

    init() {
        profils = rangement.lireProfils()
        if let signet = UserDefaults.standard.data(forKey: Famille.cleDossier) {
            var perime = false
            dossier = try? URL(resolvingBookmarkData: signet, bookmarkDataIsStale: &perime)
            nomDossier = dossier?.lastPathComponent
            sauvegardeEnEchec = dossier == nil
        }
    }

    // MARK: Profils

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
        sauvegarder()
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
        sauvegarder()
    }

    // MARK: Sauvegarde

    /// Reprend ce que contient déjà le dossier, puis y sauvegarde tout désormais.
    func choisirDossier(_ url: URL) {
        sauvegardePrevue?.cancel()
        let acces = url.startAccessingSecurityScopedResource()
        defer { if acces { url.stopAccessingSecurityScopedResource() } }
        do {
            _ = try Sauvegarde.restaurerDerniere(de: url, dans: rangement)
            profils = rangement.lireProfils()
            try Sauvegarde.ecrire(rangement, dans: url)
            UserDefaults.standard.set(try url.bookmarkData(), forKey: Famille.cleDossier)
            dossier = url
            nomDossier = url.lastPathComponent
            derniereSauvegarde = profils.isEmpty ? nil : Date()
            sauvegardeEnEchec = false
        } catch CocoaError.fileReadNoSuchFile {
            erreur = "La sauvegarde est encore en cours de téléchargement depuis iCloud. Réessayez dans une minute."
        } catch {
            profils = rangement.lireProfils()
            erreur = "Ce dossier n'a pas pu être utilisé. Choisissez-en un autre, par exemple sur l'iPad ou dans iCloud Drive."
        }
    }

    /// Sauvegarde après un court délai, pour laisser la feuille ouverte s'enregistrer d'abord.
    func sauvegarder() {
        guard let dossier else { return }
        let rangement = self.rangement
        sauvegardePrevue?.cancel()
        sauvegardePrevue = Task { [weak self] in
            try? await Task.sleep(for: .milliseconds(600))
            guard !Task.isCancelled else { return }
            let reussi = await Task.detached { () -> Bool in
                let acces = dossier.startAccessingSecurityScopedResource()
                defer { if acces { dossier.stopAccessingSecurityScopedResource() } }
                do {
                    try Sauvegarde.ecrire(rangement, dans: dossier)
                    return true
                } catch {
                    return false
                }
            }.value
            self?.sauvegardeEnEchec = !reussi
            if reussi { self?.derniereSauvegarde = Date() }
        }
    }
}
