import Foundation

/// Un modèle reçu après l'installation, sous forme de points (voir `Croquis.lire`).
struct ModeleAjoute: Codable, Equatable, Identifiable {
    var id: String
    var titre: String
    var theme: String
    var niveau: String
    var conseil: String?
    var points: String
    var construction: String?
    /// Référence de l'envie à laquelle ce modèle répond.
    var envie: String?

    /// Contrôlé avant usage : un fichier abîmé ne doit jamais bloquer l'application.
    var valide: Bool {
        let permis = CharacterSet(charactersIn: "abcdefghijklmnopqrstuvwxyz0123456789-")
        guard !id.isEmpty, id.count <= 60, !id.contains("--") else { return false }
        guard id.unicodeScalars.allSatisfy(permis.contains) else { return false }
        guard !titre.isEmpty, titre.count <= 80 else { return false }
        guard ModeleDessin.Theme(rawValue: theme) != nil, Niveau(rawValue: niveau) != nil else { return false }
        guard ModeleAjoute.lisible(points) else { return false }
        if let construction { return ModeleAjoute.lisible(construction) }
        return true
    }

    /// Des nombres courts, et des points qui restent dans la page.
    private static func lisible(_ texte: String) -> Bool {
        var chiffres = 0
        for octet in texte.utf8 {
            chiffres = (48...57).contains(octet) ? chiffres + 1 : 0
            if chiffres > 6 { return false }
        }
        let traces = Croquis.lire(texte)
        let page = CGRect(origin: .zero, size: Page.taille).insetBy(dx: -1, dy: -1)
        return !traces.isEmpty && traces.allSatisfy { $0.forme.points.allSatisfy(page.contains) }
    }
}

/// Le fichier qu'on ouvre pour ajouter des modèles.
struct PaquetModeles: Codable {
    enum Erreur: Error { case autreFichier, tropRecent, abime }

    static let formatAttendu = "carnet-modeles"
    static let versionConnue = 1

    var format = PaquetModeles.formatAttendu
    var version = PaquetModeles.versionConnue
    var modeles: [ModeleAjoute]

    private struct Entete: Decodable {
        var format: String
        var version: Int
    }

    static func lire(_ donnees: Data) throws -> [ModeleAjoute] {
        guard donnees.count < 20_000_000,
              let entete = try? JSONDecoder().decode(Entete.self, from: donnees),
              entete.format == formatAttendu else { throw Erreur.autreFichier }
        guard entete.version <= versionConnue else { throw Erreur.tropRecent }
        guard let paquet = try? JSONDecoder().decode(PaquetModeles.self, from: donnees),
              !paquet.modeles.isEmpty, paquet.modeles.allSatisfy(\.valide) else { throw Erreur.abime }
        return paquet.modeles
    }
}

/// Les modèles ajoutés, lus par la bibliothèque et par la sauvegarde en arrière-plan.
enum Ajouts {
    private static let verrou = NSLock()
    private static var liste: [ModeleDessin] = []

    static var modeles: [ModeleDessin] {
        verrou.lock()
        defer { verrou.unlock() }
        return liste
    }

    static func charger(_ ajoutes: [ModeleAjoute]) {
        let nouveaux = ajoutes.compactMap { ModeleDessin($0) }
        verrou.lock()
        liste = nouveaux
        verrou.unlock()
    }

    /// Un modèle déjà présent est remplacé par sa nouvelle version.
    static func reunir(_ anciens: [ModeleAjoute], _ nouveaux: [ModeleAjoute]) -> [ModeleAjoute] {
        var tous = anciens
        for modele in nouveaux {
            if let i = tous.firstIndex(where: { $0.id == modele.id }) {
                tous[i] = modele
            } else {
                tous.append(modele)
            }
        }
        return tous
    }
}

extension Rangement {
    private var fichierAjouts: URL { racine.appendingPathComponent("modeles-ajoutes.json") }

    func lireAjouts() -> [ModeleAjoute] {
        guard let donnees = try? Data(contentsOf: fichierAjouts) else { return [] }
        return ((try? JSONDecoder().decode([ModeleAjoute].self, from: donnees)) ?? []).filter(\.valide)
    }

    func ecrireAjouts(_ ajouts: [ModeleAjoute]) throws {
        try JSONEncoder().encode(ajouts).write(to: fichierAjouts, options: .atomic)
    }
}
