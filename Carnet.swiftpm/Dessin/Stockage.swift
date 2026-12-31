import Foundation
import PencilKit

/// Enregistre les dessins sur l'iPad, dans le dossier de l'application.
enum Stockage {
    private static func fichier(_ nom: String) -> URL {
        URL.documentsDirectory.appending(path: nom + ".drawing")
    }

    static func lire(_ nom: String) -> PKDrawing {
        let url = fichier(nom)
        guard let donnees = try? Data(contentsOf: url) else { return PKDrawing() }
        if let dessin = try? PKDrawing(data: donnees) { return dessin }
        // Fichier illisible : on le met de côté plutôt que de l'écraser.
        let copie = nom + "-illisible-\(Int(Date().timeIntervalSince1970))"
        try? FileManager.default.moveItem(at: url, to: fichier(copie))
        return PKDrawing()
    }

    static func ecrire(_ dessin: PKDrawing, nom: String) throws {
        try dessin.dataRepresentation().write(to: fichier(nom), options: .atomic)
    }
}
