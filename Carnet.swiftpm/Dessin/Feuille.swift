import SwiftUI
import PencilKit

/// Relie la feuille PencilKit au reste de l'application.
@MainActor
final class ControleurFeuille: NSObject, ObservableObject, PKCanvasViewDelegate {
    let canvas = PKCanvasView()

    @Published private(set) var estVide = true
    @Published private(set) var erreurEnregistrement = false

    /// Appelé à la fin de chaque nouveau trait.
    var traitTermine: (([PointTrace]) -> Void)?

    private let fichier: URL?
    private var nombreTraits = 0
    private var modifie = false
    private var enregistrementPrevu: Task<Void, Never>?

    /// - Parameter fichier: où garder le dessin, ou `nil` pour une feuille d'exercice non conservée.
    init(fichier: URL?) {
        self.fichier = fichier
        super.init()
        canvas.backgroundColor = .clear
        canvas.isOpaque = false
        // Sans cela, PencilKit inverse les couleurs en mode sombre.
        canvas.overrideUserInterfaceStyle = .light
        canvas.isScrollEnabled = false
        canvas.bounces = false
        canvas.contentInsetAdjustmentBehavior = .never
        if let fichier {
            canvas.drawing = Stockage.lire(fichier)
        }
        nombreTraits = canvas.drawing.strokes.count
        estVide = nombreTraits == 0
        canvas.delegate = self
    }

    func annuler() { canvas.undoManager?.undo() }
    func retablir() { canvas.undoManager?.redo() }

    func effacerTout() {
        canvas.drawing = PKDrawing()
        canvas.undoManager?.removeAllActions()
        nombreTraits = 0
        estVide = true
        modifie = true
        enregistrer()
    }

    /// Range une copie du dessin dans le carnet, puis donne une feuille vierge.
    func garderEtRecommencer() {
        guard let fichier, !estVide else { return }
        modifie = true
        enregistrer()
        guard !erreurEnregistrement else { return }
        do {
            try Rangement.archiver(fichier)
            effacerTout()
        } catch {
            erreurEnregistrement = true
        }
    }

    func enregistrer() {
        enregistrementPrevu?.cancel()
        guard let fichier, modifie else { return }
        do {
            try Stockage.ecrire(canvas.drawing, dans: fichier)
            modifie = false
            erreurEnregistrement = false
        } catch {
            erreurEnregistrement = true
        }
    }

    /// Zone occupée par le dessin, dans la page logique.
    var cadreDessin: CGRect { canvas.drawing.bounds }

    /// Image de la page entière sur fond papier.
    func image() -> UIImage { Stockage.image(canvas.drawing, echelle: 2) }

    // MARK: PKCanvasViewDelegate

    func canvasViewDrawingDidChange(_ canvasView: PKCanvasView) {
        let traits = canvasView.drawing.strokes
        let nouveau = traits.count > nombreTraits
        nombreTraits = traits.count
        if estVide != traits.isEmpty { estVide = traits.isEmpty }

        if fichier != nil {
            modifie = true
            enregistrementPrevu?.cancel()
            enregistrementPrevu = Task { [weak self] in
                try? await Task.sleep(for: .seconds(1))
                guard !Task.isCancelled else { return }
                self?.enregistrer()
            }
        }

        if nouveau, let trait = traits.last, let traitTermine {
            traitTermine(trait.path.interpolatedPoints(by: .distance(5)).map {
                PointTrace(position: $0.location.applying(trait.transform), pression: $0.force)
            })
        }
    }
}

/// La feuille occupe toute la vue et garde l'échelle de la page logique.
final class ConteneurFeuille: UIView {
    let canvas: PKCanvasView

    init(canvas: PKCanvasView) {
        self.canvas = canvas
        super.init(frame: .zero)
        backgroundColor = .clear
        addSubview(canvas)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError("Non utilisé") }

    override func layoutSubviews() {
        super.layoutSubviews()
        guard bounds.width > 0, canvas.frame != bounds else { return }
        canvas.frame = bounds
        let echelle = bounds.width / Page.taille.width
        canvas.minimumZoomScale = echelle
        canvas.maximumZoomScale = echelle
        canvas.zoomScale = echelle
        canvas.contentSize = CGSize(width: Page.taille.width * echelle,
                                    height: Page.taille.height * echelle)
        canvas.contentOffset = .zero
    }
}

struct FeuillePencil: UIViewRepresentable {
    let controleur: ControleurFeuille
    @ObservedObject var palette: Palette
    let dessinerAuDoigt: Bool

    func makeUIView(context: Context) -> ConteneurFeuille {
        ConteneurFeuille(canvas: controleur.canvas)
    }

    func updateUIView(_ vue: ConteneurFeuille, context: Context) {
        vue.canvas.tool = palette.outilPencilKit
        vue.canvas.drawingPolicy = dessinerAuDoigt ? .anyInput : .pencilOnly
    }
}
