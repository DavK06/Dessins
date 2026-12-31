import Foundation
import PencilKit

/// Les dessins d'une feuille, un par calque.
struct Feuillet {
    var dessins = [PKDrawing](repeating: PKDrawing(), count: Calque.allCases.count)
    var visibles = [Bool](repeating: true, count: Calque.allCases.count)

    var estVide: Bool { dessins.allSatisfy { $0.strokes.isEmpty } }
}

/// Lit et enregistre une feuille PencilKit.
enum Stockage {
    static func lire(_ url: URL) -> Feuillet {
        guard let donnees = try? Data(contentsOf: url) else { return Feuillet() }
        if let feuillet = try? feuillet(donnees) { return feuillet }
        // Fichier illisible : on le met de côté plutôt que de l'écraser.
        let copie = url.deletingPathExtension().appendingPathExtension("illisible-" + UUID().uuidString)
        try? FileManager.default.moveItem(at: url, to: copie)
        return Feuillet()
    }

    private static func feuillet(_ donnees: Data) throws -> Feuillet {
        let contenu = try ContenuFeuille.decoder(donnees)
        var feuillet = Feuillet()
        feuillet.visibles = contenu.visibles
        for (i, calque) in contenu.calques.enumerated() where !calque.isEmpty {
            feuillet.dessins[i] = try PKDrawing(data: calque)
        }
        return feuillet
    }

    /// Une feuille vide n'est pas conservée dans le carnet.
    static func ecrire(_ feuillet: Feuillet, dans url: URL) throws {
        let gestionnaire = FileManager.default
        if feuillet.estVide {
            if gestionnaire.fileExists(atPath: url.path) { try gestionnaire.removeItem(at: url) }
            return
        }
        try gestionnaire.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        let calques: [Data] = feuillet.dessins.map { $0.strokes.isEmpty ? Data() : $0.dataRepresentation() }
        let contenu = ContenuFeuille(calques: calques, visibles: feuillet.visibles)
        try contenu.encoder().write(to: url, options: .atomic)
    }

    /// Un calque seul, sur fond transparent.
    static func apercu(_ dessin: PKDrawing) -> UIImage? {
        if dessin.strokes.isEmpty { return nil }
        var image: UIImage?
        UITraitCollection(userInterfaceStyle: .light).performAsCurrent {
            image = dessin.image(from: CGRect(origin: .zero, size: Page.taille), scale: 2)
        }
        return image
    }

    /// La feuille telle qu'on la voit : calques visibles, sur fond papier.
    static func image(_ feuillet: Feuillet, echelle: CGFloat) -> UIImage {
        let cadre = CGRect(origin: .zero, size: Page.taille)
        let format = UIGraphicsImageRendererFormat()
        format.scale = echelle
        return UIGraphicsImageRenderer(size: Page.taille, format: format).image { contexte in
            UIColor(hex: Couleurs.papierHex).setFill()
            contexte.fill(cadre)
            UITraitCollection(userInterfaceStyle: .light).performAsCurrent {
                for calque in Calque.allCases where feuillet.visibles[calque.rawValue] {
                    let dessin = feuillet.dessins[calque.rawValue]
                    if dessin.strokes.isEmpty { continue }
                    dessin.image(from: cadre, scale: echelle)
                        .draw(in: cadre, blendMode: .normal, alpha: CGFloat(calque.opacite))
                }
            }
        }
    }
}
