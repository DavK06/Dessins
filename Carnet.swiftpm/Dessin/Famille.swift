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
    @Published private(set) var ajouts: [ModeleAjoute]
    @Published private(set) var annonceAjout: String?
    @Published private(set) var envies: [Envie]

    private static let cleDossier = "dossierSauvegarde"
    private var dossier: URL?
    private var sauvegardePrevue: Task<Void, Never>?

    init() {
        profils = rangement.lireProfils()
        ajouts = rangement.lireAjouts()
        envies = rangement.lireEnvies()
        Ajouts.charger(ajouts)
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
            envies.removeAll { $0.profil == profil.id }
            try rangement.ecrireEnvies(envies)
        } catch {
            erreur = "La suppression n'a pas fonctionné. Réessayez."
        }
        sauvegarder()
    }

    // MARK: Modèles ajoutés

    func ajouterModeles(_ url: URL) {
        let acces = url.startAccessingSecurityScopedResource()
        defer { if acces { url.stopAccessingSecurityScopedResource() } }
        annonceAjout = nil
        do {
            let nouveaux = try PaquetModeles.lire(Data(contentsOf: url))
            try remplacerAjouts(Ajouts.reunir(ajouts, nouveaux))
            let titres = nouveaux.map(\.titre).joined(separator: ", ")
            annonceAjout = "C'est ajouté : \(titres). À retrouver dans Modèles."
        } catch PaquetModeles.Erreur.autreFichier {
            erreur = "Ce fichier ne contient pas de modèles Carnet. Son nom commence d'habitude par « Modeles »."
        } catch PaquetModeles.Erreur.tropRecent {
            erreur = "Ce fichier demande une version plus récente de Carnet."
        } catch PaquetModeles.Erreur.abime {
            erreur = "Ce fichier est abîmé. Rien n'a été ajouté : téléchargez-le de nouveau."
        } catch {
            erreur = "Le fichier n'a pas pu être lu. Réessayez."
        }
    }

    func retirerModele(_ modele: ModeleAjoute) {
        annonceAjout = nil
        do {
            try remplacerAjouts(ajouts.filter { $0.id != modele.id })
        } catch {
            erreur = "Le modèle n'a pas pu être retiré. Réessayez."
        }
    }

    private func remplacerAjouts(_ nouveaux: [ModeleAjoute]) throws {
        try rangement.ecrireAjouts(nouveaux)
        ajouts = nouveaux
        Ajouts.charger(nouveaux)
        sauvegarder()
    }

    // MARK: Envies

    func noterEnvie(_ sujet: String, niveau: Niveau, par profil: Profil) {
        let propre = Envie.nettoyer(sujet)
        guard !propre.isEmpty else { return }
        let reference = Envie.reference(sauf: envies.map(\.id))
        let envie = Envie(id: reference, profil: profil.id, sujet: propre, niveau: niveau)
        remplacerEnvies([envie] + envies)
    }

    func retirerEnvie(_ envie: Envie) {
        remplacerEnvies(envies.filter { $0.id != envie.id })
    }

    func marquerCopiees(_ choix: [Envie]) {
        var toutes = envies
        for i in toutes.indices where choix.contains(where: { $0.id == toutes[i].id }) {
            toutes[i].copiee = true
        }
        remplacerEnvies(toutes)
    }

    /// Les modèles ajoutés qui répondent à cette envie.
    func reponses(a envie: Envie) -> [ModeleDessin] {
        ajouts.filter { $0.envie == envie.id }.compactMap { ModeleDessin($0) }
    }

    private func remplacerEnvies(_ nouvelles: [Envie]) {
        do {
            try rangement.ecrireEnvies(nouvelles)
            envies = nouvelles
            sauvegarder()
        } catch {
            erreur = "L'envie n'a pas pu être enregistrée. Vérifiez l'espace libre de l'iPad."
        }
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
            ajouts = rangement.lireAjouts()
            envies = rangement.lireEnvies()
            Ajouts.charger(ajouts)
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
