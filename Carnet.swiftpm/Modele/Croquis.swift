import Foundation

/// Modèles techniques enregistrés comme listes de points : l'iPad n'a aucun calcul à compiler.
enum Croquis {
    /// Une trace par ligne : une lettre pour l'encre, puis les coordonnées en quarts de point.
    static func lire(_ texte: String) -> [Trace] {
        var traces: [Trace] = []
        var encre: UInt8 = 0
        var nombres: [Int] = []
        var nombre = 0
        var enCours = false
        var negatif = false

        func finirNombre() {
            if enCours { nombres.append(negatif ? -nombre : nombre) }
            nombre = 0
            enCours = false
            negatif = false
        }
        func finirLigne() {
            finirNombre()
            if let trace = trace(encre, nombres) { traces.append(trace) }
            nombres.removeAll(keepingCapacity: true)
            encre = 0
        }
        for octet in texte.utf8 {
            switch octet {
            case 10: finirLigne()
            case 32: finirNombre()
            case 45: negatif = true
            case 48...57:
                nombre = nombre * 10 + Int(octet - 48)
                enCours = true
            default: encre = octet
            }
        }
        finirLigne()
        return traces
    }

    private static func trace(_ lettre: UInt8, _ nombres: [Int]) -> Trace? {
        var valeurs = nombres
        let encre: Encre
        switch lettre {
        case 116: encre = .trait
        case 99: encre = .contour
        case 104: encre = .hachure
        case 112: encre = .papier
        case 97: encre = .accent
        case 98: encre = .aplatAccent
        case 102: encre = .fantome
        case 108: encre = .construction
        case 103:
            guard !valeurs.isEmpty else { return nil }
            encre = .aplat(CGFloat(valeurs.removeFirst()) / 1000)
        default: return nil
        }
        var points: [CGPoint] = []
        var i = 0
        while i + 1 < valeurs.count {
            points.append(CGPoint(x: CGFloat(valeurs[i]) / 4, y: CGFloat(valeurs[i + 1]) / 4))
            i += 2
        }
        return points.isEmpty ? nil : Trace(forme: .ligne(points), encre: encre)
    }

    // Lus une seule fois, au premier affichage.
    static let monarque: [Trace] = lire(monarquePoints)
    static let grandDuc: [Trace] = lire(grandDucPoints)
    static let mannequin: [Trace] = lire(mannequinPoints)
    static let portraitOmbre: [Trace] = lire(portraitOmbrePoints)
    static let plume: [Trace] = lire(plumePoints)
    static let pommeDePin: [Trace] = lire(pommeDePinPoints)
    static let arbre: [Trace] = lire(arbrePoints)
    static let montgolfiere: [Trace] = lire(montgolfierePoints)
    static let moulin: [Trace] = lire(moulinPoints)
    static let solides: [Trace] = lire(solidesPoints)
    static let violon: [Trace] = lire(violonPoints)
    static let nef: [Trace] = lire(nefPoints)
    static let horlogerie: [Trace] = lire(horlogeriePoints)

    static func construction(_ id: String) -> [Trace]? {
        switch id {
        case "monarque": return lire(monarqueConstruction)
        case "grand-duc": return lire(grandDucConstruction)
        case "mannequin": return lire(mannequinConstruction)
        case "portrait-ombre": return lire(portraitOmbreConstruction)
        case "plume": return lire(plumeConstruction)
        case "pomme-de-pin": return lire(pommeDePinConstruction)
        case "arbre": return lire(arbreConstruction)
        case "montgolfiere": return lire(montgolfiereConstruction)
        case "moulin": return lire(moulinConstruction)
        case "solides": return lire(solidesConstruction)
        case "violon": return lire(violonConstruction)
        case "nef": return lire(nefConstruction)
        case "horlogerie": return lire(horlogerieConstruction)
        default: return nil
        }
    }

    static func conseil(_ id: String) -> String? {
        switch id {
        case "monarque": return "Dessine d'abord le contour d'une aile, puis reporte ses largeurs de l'autre côté de l'axe. Pose les cellules claires avant de foncer les nervures."
        case "grand-duc": return "Pose le corps, un œuf, et la tête, un ovale large. Les yeux sont sur la même horizontale. Dessine les plumes rangée par rangée : ici, celles du haut recouvrent celles du bas."
        case "mannequin": return "Commence par la ligne des épaules et celle du bassin : elles donnent la pose. Ajoute les articulations, puis habille-les de volumes simples."
        case "portrait-ombre": return "Les yeux sont à mi-hauteur du crâne, séparés par la largeur d'un œil. Décide d'où vient la lumière, puis modèle le côté opposé avec des hachures croisées. Dessine les cheveux par masses, jamais un par un."
        case "plume": return "Une seule courbe pour la tige. Toutes les barbes partent en oblique vers la pointe, et leur longueur dessine le contour. Quelques fentes irrégulières la rendent naturelle."
        case "pomme-de-pin": return "Les écailles suivent des diagonales croisées. Elles sont larges au centre, étroites sur les bords et petites vers la pointe : elles tournent autour du volume."
        case "arbre": return "Une branche est toujours plus fine que celle qui la porte. Pars du tronc, divise, et recommence. Observe aussi la forme des vides entre les branches."
        case "montgolfiere": return "Trace l'axe vertical, puis la moitié gauche et la moitié droite. Les fuseaux se resserrent vers les bords et les bandes sont courbes : c'est ce qui donne le volume."
        case "moulin": return "Place l'axe de la tour, puis le croisement des ailes : elles sont à angle droit. Les tulipes proches sont plus grandes que les lointaines."
        case "solides": return "Une seule lumière, en haut à gauche. Chaque solide a un côté clair, un côté foncé et une ombre portée. Le cylindre et la boule passent en douceur du clair au foncé."
        case "violon": return "Travaille à partir de l'axe vertical et de trois largeurs : épaules, taille, hanches. Reporte chaque mesure des deux côtés. Les cordes sont tendues : trace-les d'un geste."
        case "nef": return "Un seul point de fuite, au centre du chœur. Construis la première arche, puis les suivantes, de plus en plus petites et serrées. Termine par les nervures et les ombres des bas-côtés."
        case "horlogerie": return "Trace les cercles et leurs centres, puis divise-les en parts égales avant de poser les dents. Là où deux roues se touchent, une dent tombe dans un creux."
        default: return nil
        }
    }
}
