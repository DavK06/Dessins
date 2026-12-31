import Foundation

/// Un dessin souhaité par quelqu'un de la famille.
struct Envie: Codable, Equatable, Identifiable {
    /// Référence courte, reprise dans le fichier de modèles qui y répond.
    var id: String
    var profil: String
    var sujet: String
    var niveau: Niveau
    var copiee = false

    static let longueurMax = 120
    private static let signes = Array("ABCDEFGHJKMNPQRSTUVWXYZ23456789")

    static func reference(sauf prises: [String]) -> String {
        while true {
            let code = String((0..<5).map { _ in signes[Int.random(in: 0..<signes.count)] })
            if !prises.contains(code) { return code }
        }
    }

    /// Une seule ligne, sans espaces inutiles.
    static func nettoyer(_ texte: String) -> String {
        let mots = texte.components(separatedBy: .whitespacesAndNewlines).filter { !$0.isEmpty }
        return String(mots.joined(separator: " ").prefix(longueurMax))
    }

    /// Le texte à coller dans la conversation. Aucun prénom n'y figure.
    static func demande(_ envies: [Envie]) -> String {
        var lignes = ["Voici nos envies de nouveaux modèles pour l'application Carnet"]
        lignes[0] += " (méthode dans le README, « Modèles à la demande ») :"
        for envie in envies {
            lignes.append("- \(envie.sujet) (\(envie.niveau.nom)) [\(envie.id)]")
        }
        lignes.append("Merci de m'envoyer le fichier de modèles à ajouter.")
        return lignes.joined(separator: "\n")
    }
}

extension Rangement {
    private var fichierEnvies: URL { racine.appendingPathComponent("envies.json") }

    func lireEnvies() -> [Envie] {
        guard let donnees = try? Data(contentsOf: fichierEnvies) else { return [] }
        return (try? JSONDecoder().decode([Envie].self, from: donnees)) ?? []
    }

    func ecrireEnvies(_ envies: [Envie]) throws {
        try JSONEncoder().encode(envies).write(to: fichierEnvies, options: .atomic)
    }
}
