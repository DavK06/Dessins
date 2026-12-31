import Foundation
import PencilKit

/// Lit et enregistre une feuille PencilKit.
enum Stockage {
    static func lire(_ url: URL) -> PKDrawing {
        guard let donnees = try? Data(contentsOf: url) else { return PKDrawing() }
        if let dessin = try? PKDrawing(data: donnees) { return dessin }
        // Fichier illisible : on le met de côté plutôt que de l'écraser.
        let copie = url.deletingPathExtension().appendingPathExtension("illisible-" + UUID().uuidString)
        try? FileManager.default.moveItem(at: url, to: copie)
        return PKDrawing()
    }

    /// Une feuille vide n'est pas conservée dans le carnet.
    static func ecrire(_ dessin: PKDrawing, dans url: URL) throws {
        let gestionnaire = FileManager.default
        if dessin.strokes.isEmpty {
            if gestionnaire.fileExists(atPath: url.path) { try gestionnaire.removeItem(at: url) }
            return
        }
        try gestionnaire.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        try dessin.dataRepresentation().write(to: url, options: .atomic)
    }

    static func image(_ dessin: PKDrawing, echelle: CGFloat) -> UIImage {
        let cadre = CGRect(origin: .zero, size: Page.taille)
        let format = UIGraphicsImageRendererFormat()
        format.scale = echelle
        return UIGraphicsImageRenderer(size: Page.taille, format: format).image { contexte in
            UIColor(hex: Couleurs.papierHex).setFill()
            contexte.fill(cadre)
            UITraitCollection(userInterfaceStyle: .light).performAsCurrent {
                dessin.image(from: cadre, scale: echelle).draw(in: cadre)
            }
        }
    }
}
