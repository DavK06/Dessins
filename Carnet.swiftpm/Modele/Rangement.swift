import Foundation

struct Profil: Codable, Identifiable, Equatable {
    var id = UUID().uuidString
    var prenom: String
    var niveau: Niveau
    var couleur: UInt32
    var coursTermines: [String] = []

    var initiale: String { String(prenom.prefix(1)).uppercased() }

    /// Couleurs assez foncées pour une initiale blanche.
    static let couleurs: [UInt32] = [0xA94A2C, 0x3F7550, 0x2F6DB0, 0x7A4E9E, 0x855432, 0xB03A62]
}

struct DessinGarde: Identifiable, Equatable {
    let fichier: URL
    let titre: String
    let date: Date

    var id: String { "\(fichier.lastPathComponent)-\(date.timeIntervalSince1970)" }
}

/// Organise les fichiers : la liste des profils et un dossier de dessins par personne.
struct Rangement {
    let racine: URL
    static let suffixe = "drawing"

    private var fichierProfils: URL { racine.appendingPathComponent("profils.json") }

    // MARK: Profils

    func lireProfils() -> [Profil] {
        guard let donnees = try? Data(contentsOf: fichierProfils) else { return [] }
        if let profils = try? JSONDecoder().decode([Profil].self, from: donnees) { return profils }
        // Liste illisible : on la met de côté plutôt que de l'écraser.
        let copie = racine.appendingPathComponent("profils-illisible-\(UUID().uuidString).json")
        try? FileManager.default.moveItem(at: fichierProfils, to: copie)
        return []
    }

    func ecrireProfils(_ profils: [Profil]) throws {
        try JSONEncoder().encode(profils).write(to: fichierProfils, options: .atomic)
    }

    func supprimerDossier(de profil: Profil) throws {
        let url = dossier(de: profil)
        guard FileManager.default.fileExists(atPath: url.path) else { return }
        try FileManager.default.removeItem(at: url)
    }

    // MARK: Dessins

    func dossier(de profil: Profil) -> URL {
        racine.appendingPathComponent("dessins").appendingPathComponent(profil.id)
    }

    func fichier(_ nom: String, de profil: Profil) -> URL {
        dossier(de: profil).appendingPathComponent(nom + "." + Rangement.suffixe)
    }

    func nouvelleFeuille(de profil: Profil) -> URL {
        fichier("libre-" + UUID().uuidString, de: profil)
    }

    /// Les dessins d'une personne, du plus récent au plus ancien.
    func dessins(de profil: Profil) -> [DessinGarde] {
        fichiersDessin(dans: dossier(de: profil)).map { url in
            let valeurs = try? url.resourceValues(forKeys: [.contentModificationDateKey])
            let nom = url.deletingPathExtension().lastPathComponent
            return DessinGarde(fichier: url, titre: Rangement.titre(nom),
                               date: valeurs?.contentModificationDate ?? .distantPast)
        }
        .sorted { $0.date > $1.date }
    }

    /// Les versions précédentes ne connaissaient pas les profils :
    /// leurs dessins rejoignent le carnet de la première personne créée.
    func adopterAnciensDessins(pour profil: Profil) throws {
        let anciens = fichiersDessin(dans: racine)
        guard !anciens.isEmpty else { return }
        try FileManager.default.createDirectory(at: dossier(de: profil), withIntermediateDirectories: true)
        for url in anciens {
            let destination = dossier(de: profil).appendingPathComponent(url.lastPathComponent)
            try FileManager.default.moveItem(at: url, to: destination)
        }
    }

    /// Garde une copie du dessin sous un autre nom, pour pouvoir recommencer la feuille.
    static func archiver(_ url: URL) throws {
        let nom = url.deletingPathExtension().lastPathComponent
        let base = nom.components(separatedBy: "--")[0]
        let copie = url.deletingLastPathComponent()
            .appendingPathComponent(base + "--" + UUID().uuidString + "." + suffixe)
        try FileManager.default.copyItem(at: url, to: copie)
    }

    static func titre(_ nom: String) -> String {
        let base = nom.components(separatedBy: "--")[0]
        if let lecon = Lecon.toutes.first(where: { $0.id == base }) { return lecon.titre }
        if let modele = (ModeleDessin.tous + Ajouts.modeles).first(where: { $0.nomFichier == base }) { return modele.titre }
        for cours in Cours.tous {
            for (numero, page) in cours.pages.enumerated() where cours.nomDessin(numero) == base {
                return page.titre + " · " + cours.titre
            }
        }
        return base.contains("libre") ? "Feuille libre" : "Dessin"
    }

    private func fichiersDessin(dans dossier: URL) -> [URL] {
        let contenu = try? FileManager.default.contentsOfDirectory(
            at: dossier, includingPropertiesForKeys: [.contentModificationDateKey])
        return (contenu ?? []).filter { $0.pathExtension == Rangement.suffixe }
    }
}
