import SwiftUI
import PencilKit

extension UIColor {
    convenience init(hex: UInt32) {
        self.init(red: CGFloat((hex >> 16) & 0xFF) / 255,
                  green: CGFloat((hex >> 8) & 0xFF) / 255,
                  blue: CGFloat(hex & 0xFF) / 255,
                  alpha: 1)
    }
}

/// L'outil, la couleur et l'épaisseur choisis.
@MainActor
final class Palette: ObservableObject {
    @Published private(set) var outil: Outil
    @Published var teinte: Teinte = Teinte.toutes[0]
    /// 0 = fin, 1 = moyen, 2 = épais.
    @Published var epaisseur = 1

    private var outilPrecedent: Outil

    init(niveau: Niveau) {
        outil = niveau.outils[0]
        outilPrecedent = niveau.outils[0]
    }

    func choisir(_ nouveau: Outil) {
        guard nouveau != outil else { return }
        outilPrecedent = outil
        outil = nouveau
    }

    /// Double-tape sur le Pencil : passe à la gomme, puis revient à l'outil précédent.
    func basculerGomme() {
        choisir(outil == .gomme ? outilPrecedent : .gomme)
    }

    var outilPencilKit: PKTool {
        switch outil {
        case .crayon: return encre(.pencil)
        case .craie: return encre(.crayon)
        case .feutre: return encre(.monoline)
        case .pinceau: return encre(.watercolor)
        case .marqueur: return encre(.marker)
        case .plume: return encre(.fountainPen)
        case .stylo: return encre(.pen)
        case .estompe:
            // Simple voile montrant où l'on frotte : la feuille le remplace à la fin du geste.
            let plage = PKInkingTool.InkType.marker.validWidthRange
            let largeur = min(plage.upperBound, (rayonEstompe ?? 0) * 1.4)
            return PKInkingTool(.marker, color: UIColor(hex: 0x9A9590).withAlphaComponent(0.2), width: largeur)
        case .lasso: return PKLassoTool()
        case .gomme: return PKEraserTool(.bitmap, width: [12, 30, 70][epaisseur])
        }
    }

    /// Rayon frotté, en unités de la page. `nil` pour les autres outils.
    var rayonEstompe: CGFloat? {
        outil == .estompe ? [16, 28, 46][epaisseur] : nil
    }

    private func encre(_ type: PKInkingTool.InkType) -> PKInkingTool {
        let plage = type.validWidthRange
        let part: CGFloat = [0.08, 0.3, 0.8][epaisseur]
        let largeur = plage.lowerBound + (plage.upperBound - plage.lowerBound) * part
        return PKInkingTool(type, color: UIColor(hex: teinte.hex), width: largeur)
    }
}
