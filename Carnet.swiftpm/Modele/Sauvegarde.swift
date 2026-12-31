import Foundation

/// Tout le contenu de l'application dans un seul fichier.
struct Sauvegarde: Codable {
    struct Dessin: Codable {
        var profil: String
        var nom: String
        var date: Date
        var donnees: Data
    }

    var version = 1
    var profils: [Profil]
    var dessins: [Dessin]
    /// Absent des sauvegardes antérieures à la version 1.3.
    var modeles: [ModeleAjoute]?
    /// Absent des sauvegardes antérieures à la version 1.4.
    var envies: [Envie]?

    static let prefixe = "Carnet-sauvegarde-"
    /// Nombre de jours conservés dans le dossier.
    static let conservees = 10

    init(de rangement: Rangement) throws {
        profils = rangement.lireProfils()
        dessins = []
        modeles = rangement.lireAjouts()
        envies = rangement.lireEnvies()
        for profil in profils {
            for dessin in rangement.dessins(de: profil) {
                dessins.append(Dessin(profil: profil.id,
                                      nom: dessin.fichier.deletingPathExtension().lastPathComponent,
                                      date: dessin.date,
                                      donnees: try Data(contentsOf: dessin.fichier)))
            }
        }
    }

    /// Ajoute le contenu de la sauvegarde sans jamais écraser ce qui est déjà là.
    func restaurer(dans rangement: Rangement) throws {
        let gestionnaire = FileManager.default
        var tous = rangement.lireProfils()
        for profil in profils {
            if let i = tous.firstIndex(where: { $0.id == profil.id }) {
                let nouveaux = profil.coursTermines.filter { !tous[i].coursTermines.contains($0) }
                tous[i].coursTermines += nouveaux
            } else {
                tous.append(profil)
            }
        }
        for dessin in dessins {
            guard let profil = tous.first(where: { $0.id == dessin.profil }) else { continue }
            var url = rangement.fichier(dessin.nom, de: profil)
            if let existant = try? Data(contentsOf: url) {
                if existant == dessin.donnees { continue }
                // Deux versions différentes : on garde les deux.
                let base = dessin.nom.components(separatedBy: "--")[0]
                url = rangement.fichier(base + "--" + UUID().uuidString, de: profil)
                let dejaRestaure = rangement.dessins(de: profil).contains { present in
                    let nom = present.fichier.deletingPathExtension().lastPathComponent
                    return nom.components(separatedBy: "--")[0] == base
                        && (try? Data(contentsOf: present.fichier)) == dessin.donnees
                }
                if dejaRestaure { continue }
            }
            try gestionnaire.createDirectory(at: rangement.dossier(de: profil), withIntermediateDirectories: true)
            try dessin.donnees.write(to: url, options: .atomic)
            try? gestionnaire.setAttributes([.modificationDate: dessin.date], ofItemAtPath: url.path)
        }
        let presents = rangement.lireAjouts()
        let manquants = (modeles ?? []).filter { recu in recu.valide && !presents.contains { $0.id == recu.id } }
        if !manquants.isEmpty { try rangement.ecrireAjouts(presents + manquants) }
        let notees = rangement.lireEnvies()
        let oubliees = (envies ?? []).filter { recue in !notees.contains { $0.id == recue.id } }
        if !oubliees.isEmpty { try rangement.ecrireEnvies(notees + oubliees) }
        try rangement.ecrireProfils(tous)
    }

    // MARK: Dossier choisi par la famille

    static func nomFichier(_ date: Date) -> String {
        let format = DateFormatter()
        format.locale = Locale(identifier: "en_US_POSIX")
        format.dateFormat = "yyyy-MM-dd"
        return prefixe + format.string(from: date) + ".json"
    }

    /// Les sauvegardes d'un dossier, de la plus récente à la plus ancienne.
    static func fichiers(dans dossier: URL) throws -> [URL] {
        try FileManager.default.contentsOfDirectory(at: dossier, includingPropertiesForKeys: nil)
            .filter { $0.lastPathComponent.hasPrefix(prefixe) && $0.pathExtension == "json" }
            .sorted { $0.lastPathComponent > $1.lastPathComponent }
    }

    static func lire(_ url: URL) throws -> Sauvegarde {
        try JSONDecoder().decode(Sauvegarde.self, from: Data(contentsOf: url))
    }

    /// Écrit la sauvegarde du jour, la relit pour la contrôler, puis retire les plus anciennes.
    static func ecrire(_ rangement: Rangement, dans dossier: URL, date: Date = Date()) throws {
        let sauvegarde = try Sauvegarde(de: rangement)
        // Rien à sauvegarder : on ne remplace surtout pas une sauvegarde existante.
        guard !sauvegarde.profils.isEmpty else { return }
        let url = dossier.appendingPathComponent(nomFichier(date))
        try JSONEncoder().encode(sauvegarde).write(to: url, options: .atomic)
        _ = try lire(url)
        for ancienne in try fichiers(dans: dossier).dropFirst(conservees) {
            try? FileManager.default.removeItem(at: ancienne)
        }
    }

    /// Reprend la sauvegarde lisible la plus récente. Renvoie `false` s'il n'y en a aucune.
    static func restaurerDerniere(de dossier: URL, dans rangement: Rangement) throws -> Bool {
        // Sauvegardes iCloud pas encore téléchargées : les ignorer ferait croire à un dossier vide.
        let enAttente = try FileManager.default.contentsOfDirectory(at: dossier, includingPropertiesForKeys: nil)
            .filter { $0.lastPathComponent.hasPrefix("." + prefixe) && $0.pathExtension == "icloud" }
        if !enAttente.isEmpty {
            #if canImport(UIKit)
            for url in enAttente { try? FileManager.default.startDownloadingUbiquitousItem(at: url) }
            #endif
            throw CocoaError(.fileReadNoSuchFile)
        }
        let existantes = try fichiers(dans: dossier)
        for url in existantes {
            if let sauvegarde = try? lire(url) {
                try sauvegarde.restaurer(dans: rangement)
                return true
            }
        }
        if !existantes.isEmpty { throw CocoaError(.fileReadCorruptFile) }
        return false
    }
}
