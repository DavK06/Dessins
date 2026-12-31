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

    /// La règle d'Apple, posée sur la feuille.
    @Published var regle = false { didSet { canvas.isRulerActive = regle } }

    /// Rayon de l'estompe quand elle est choisie.
    private var rayonEstompe: CGFloat?
    private var gommeActive = false
    /// Historique du calque actif. L'estompe change des traits existants,
    /// ce que l'annulation de PencilKit ne sait pas défaire.
    private var passe: [PKDrawing] = []
    private var futur: [PKDrawing] = []
    private var actuel = PKDrawing()
    private var enGeste = false
    private var nouveauGeste = false
    private var changeParNous = false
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
        actuel = canvas.drawing
        nombreTraits = actuel.strokes.count
        estVide = feuillet.estVide
        for autre in Calque.allCases where autre != calque {
            apercus[autre] = Stockage.apercu(dessins[autre.rawValue])
        }
        canvas.delegate = self
    }

    func annuler() {
        guard let avant = passe.popLast() else { return }
        futur.append(actuel)
        revenir(a: avant)
    }

    func retablir() {
        guard let apres = futur.popLast() else { return }
        passe.append(actuel)
        revenir(a: apres)
    }

    private func revenir(a dessin: PKDrawing) {
        montrer(dessin)
        actualiserEstVide()
        programmerEnregistrement()
    }

    private func retenir(_ dessin: PKDrawing) {
        passe.append(dessin)
        if passe.count > 80 { passe.removeFirst() }
        futur = []
    }

    /// Remplace le dessin affiché, sans que ce soit pris pour un geste.
    private func montrer(_ dessin: PKDrawing) {
        actuel = dessin
        nombreTraits = dessin.strokes.count
        changeParNous = true
        canvas.drawing = dessin
        canvas.undoManager?.removeAllActions()
    }

    // MARK: Estompe

    func regler(estompe rayon: CGFloat?, gomme: Bool) {
        if rayonEstompe != nil, rayon != rayonEstompe { estomper() }
        rayonEstompe = rayon
        gommeActive = gomme
    }

    /// Les gestes de l'estompe laissent un voile : on l'enlève et on fond les traits qu'il touche.
    private func estomper() {
        guard let rayon = rayonEstompe, !enGeste else { return }
        let traits = canvas.drawing.strokes
        guard traits.count > nombreTraits else { return }
        var resultat = Array(traits[..<nombreTraits])
        var touche = false
        for voile in traits[nombreTraits...] {
            let geste: [CGPoint] = voile.path.interpolatedPoints(by: .distance(5)).map {
                $0.location.applying(voile.transform)
            }
            let frottement = Frottement(geste, rayon: rayon)
            for i in resultat.indices {
                if let fondu = ControleurFeuille.fondre(resultat[i], frottement) {
                    resultat[i] = fondu
                    touche = true
                }
            }
        }
        if touche {
            retenir(actuel)
            montrer(PKDrawing(strokes: resultat))
            programmerEnregistrement()
        } else {
            montrer(actuel)
        }
    }

    /// Seuls le crayon et la craie s'estompent, comme sur le papier. `nil` si le trait n'est pas touché.
    private static func fondre(_ trait: PKStroke, _ frottement: Frottement) -> PKStroke? {
        let encre = trait.ink.inkType
        guard encre == .pencil || encre == .crayon else { return nil }
        guard trait.renderBounds.intersects(frottement.cadre) else { return nil }
        var touche = false
        var points: [PKStrokePoint] = []
        for p in trait.path {
            let force = frottement.force(en: p.location.applying(trait.transform))
            guard force > 0.01 else {
                points.append(p)
                continue
            }
            touche = true
            let taille = CGSize(width: Frottement.largeur(p.size.width, force: force),
                                height: Frottement.largeur(p.size.height, force: force))
            points.append(PKStrokePoint(location: p.location, timeOffset: p.timeOffset, size: taille,
                                        opacity: Frottement.opacite(p.opacity, force: force), force: p.force,
                                        azimuth: p.azimuth, altitude: p.altitude))
        }
        guard touche else { return nil }
        var copie = trait
        copie.path = PKStrokePath(controlPoints: points, creationDate: trait.path.creationDate)
        return copie
    }

    // MARK: Calques

    func activer(_ nouveau: Calque) {
        if !visibles[nouveau.rawValue] {
            visibles[nouveau.rawValue] = true
            programmerEnregistrement()
        }
        guard nouveau != calque else { return }
        let quitte = dessinActif
        dessins[calque.rawValue] = quitte
        apercus[calque] = Stockage.apercu(quitte)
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
        // Annuler ne doit pas rejouer un trait d'un autre calque.
        passe = []
        futur = []
        montrer(dessin)
    }

    /// Le calque actif, sans le voile d'une estompe en cours.
    private var dessinActif: PKDrawing { rayonEstompe == nil ? canvas.drawing : actuel }

    /// Tous les calques, avec le dessin en cours.
    private var feuillet: Feuillet {
        var tous = Feuillet(dessins: dessins, visibles: visibles)
        tous.dessins[calque.rawValue] = dessinActif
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

    func canvasViewDidBeginUsingTool(_ canvasView: PKCanvasView) {
        enGeste = true
        nouveauGeste = true
        changeParNous = false
    }

    func canvasViewDidEndUsingTool(_ canvasView: PKCanvasView) {
        enGeste = false
        estomperEnsuite()
    }

    /// Après le retour de PencilKit, pour ne pas changer la feuille pendant qu'il la met à jour.
    private func estomperEnsuite() {
        guard rayonEstompe != nil else { return }
        Task { [weak self] in self?.estomper() }
    }

    private func actualiserEstVide() {
        let actif = calque.rawValue
        let autresVides = dessins.indices.allSatisfy { $0 == actif || dessins[$0].strokes.isEmpty }
        let vide = nombreTraits == 0 && autresVides
        if estVide != vide { estVide = vide }
    }

    func canvasViewDrawingDidChange(_ canvasView: PKCanvasView) {
        let dessin = canvasView.drawing
        let traits = dessin.strokes
        if changeParNous {
            changeParNous = false
            if traits.count == nombreTraits { return }
        }
        if rayonEstompe != nil {
            estomperEnsuite()
            return
        }
        // La gomme prévient plusieurs fois par geste : une seule étape à annuler.
        if nouveauGeste || !gommeActive { retenir(actuel) }
        nouveauGeste = false
        actuel = dessin
        let nouveau = traits.count > nombreTraits
        nombreTraits = traits.count
        actualiserEstVide()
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
        controleur.regler(estompe: palette.rayonEstompe, gomme: palette.outil == .gomme)
        vue.canvas.tool = palette.outilPencilKit
        vue.canvas.drawingPolicy = dessinerAuDoigt ? .anyInput : .pencilOnly
    }
}
