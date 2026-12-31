import SwiftUI
import PencilKit

/// Relie la feuille PencilKit au reste de l'application.
@MainActor
final class ControleurFeuille: NSObject, ObservableObject, PKCanvasViewDelegate {
    let canvas = PKCanvasView()

    @Published private(set) var estVide = true
    @Published private(set) var erreurEnregistrement = false
    /// Calque sur lequel on dessine. Les autres sont affichés en images fixes.
    @Published private(set) var calque = Calque.trait
    @Published private(set) var visibles: [Bool]
    @Published private(set) var apercus: [Calque: UIImage] = [:]

    /// Appelé à la fin de chaque nouveau trait.
    var traitTermine: (([PointTrace]) -> Void)?

    let fichier: URL?
    /// Dessins des calques. Celui du calque actif est dans `canvas`.
    private var dessins: [PKDrawing]
    private var nombreTraits = 0
    private var modifie = false
    private var enregistrementPrevu: Task<Void, Never>?

    /// - Parameter fichier: où garder le dessin, ou `nil` pour une feuille d'exercice non conservée.
    init(fichier: URL?) {
        self.fichier = fichier
        let feuillet = fichier.map(Stockage.lire) ?? Feuillet()
        dessins = feuillet.dessins
        visibles = feuillet.visibles
        super.init()
        canvas.backgroundColor = .clear
        canvas.isOpaque = false
        // Sans cela, PencilKit inverse les couleurs en mode sombre.
        canvas.overrideUserInterfaceStyle = .light
        canvas.isScrollEnabled = false
        canvas.bounces = false
        canvas.contentInsetAdjustmentBehavior = .never
        // On reprend sur le dessin au propre, ou sur un autre calque s'il est caché.
        if !visibles[calque.rawValue] {
            calque = ContenuFeuille.remplacant(de: calque, visibles: visibles) ?? .trait
            visibles[calque.rawValue] = true
        }
        canvas.drawing = dessins[calque.rawValue]
        nombreTraits = canvas.drawing.strokes.count
        estVide = feuillet.estVide
        for autre in Calque.allCases where autre != calque {
            apercus[autre] = Stockage.apercu(dessins[autre.rawValue])
        }
        canvas.delegate = self
    }

    func annuler() { canvas.undoManager?.undo() }
    func retablir() { canvas.undoManager?.redo() }

    // MARK: Calques

    func activer(_ nouveau: Calque) {
        if !visibles[nouveau.rawValue] {
            visibles[nouveau.rawValue] = true
            programmerEnregistrement()
        }
        guard nouveau != calque else { return }
        dessins[calque.rawValue] = canvas.drawing
        apercus[calque] = Stockage.apercu(canvas.drawing)
        apercus[nouveau] = nil
        calque = nouveau
        afficher(dessins[nouveau.rawValue])
    }

    /// Cache ou montre un calque. Il en reste toujours un sur lequel dessiner.
    func basculerVisibilite(_ cible: Calque) {
        if visibles[cible.rawValue] {
            guard let autre = ContenuFeuille.remplacant(de: cible, visibles: visibles) else { return }
            if cible == calque { activer(autre) }
            visibles[cible.rawValue] = false
        } else {
            visibles[cible.rawValue] = true
        }
        programmerEnregistrement()
    }

    private func afficher(_ dessin: PKDrawing) {
        nombreTraits = dessin.strokes.count
        canvas.drawing = dessin
        // Annuler ne doit pas rejouer un trait d'un autre calque.
        canvas.undoManager?.removeAllActions()
    }

    /// Tous les calques, avec le dessin en cours.
    private var feuillet: Feuillet {
        var tous = Feuillet(dessins: dessins, visibles: visibles)
        tous.dessins[calque.rawValue] = canvas.drawing
        return tous
    }

    func effacerTout() {
        let vierge = Feuillet()
        dessins = vierge.dessins
        visibles = vierge.visibles
        apercus = [:]
        calque = .trait
        afficher(PKDrawing())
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
            try Stockage.ecrire(feuillet, dans: fichier)
            modifie = false
            erreurEnregistrement = false
        } catch {
            erreurEnregistrement = true
        }
    }

    /// Zone occupée par le dessin, dans la page logique.
    /// Les traits au propre comptent seuls s'il y en a : la construction dépasse souvent.
    var cadreDessin: CGRect {
        let tous = feuillet.dessins
        let propre = tous[Calque.trait.rawValue]
        if !propre.strokes.isEmpty { return propre.bounds }
        var cadre = CGRect.null
        for dessin in tous where !dessin.strokes.isEmpty { cadre = cadre.union(dessin.bounds) }
        return cadre
    }

    /// Image de la page entière sur fond papier.
    func image() -> UIImage { Stockage.image(feuillet, echelle: 2) }

    private func programmerEnregistrement() {
        guard fichier != nil else { return }
        modifie = true
        enregistrementPrevu?.cancel()
        enregistrementPrevu = Task { [weak self] in
            try? await Task.sleep(for: .seconds(1))
            guard !Task.isCancelled else { return }
            self?.enregistrer()
        }
    }

    // MARK: PKCanvasViewDelegate

    func canvasViewDrawingDidChange(_ canvasView: PKCanvasView) {
        let traits = canvasView.drawing.strokes
        let nouveau = traits.count > nombreTraits
        nombreTraits = traits.count
        let actif = calque.rawValue
        let autresVides = dessins.indices.allSatisfy { $0 == actif || dessins[$0].strokes.isEmpty }
        let vide = traits.isEmpty && autresVides
        if estVide != vide { estVide = vide }
        programmerEnregistrement()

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
