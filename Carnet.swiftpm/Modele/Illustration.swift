import Foundation

enum Encre: Equatable {
    /// Trait de dessin normal.
    case trait
    /// Bord d'une silhouette, dont la moitié intérieure sera recouverte.
    case contour
    /// Trait de construction, léger.
    case construction
    /// Ce qu'il faut remarquer, en couleur.
    case accent
    /// Hachure fine.
    case hachure
    /// Surface grise, de 0 (papier) à 1 (graphite).
    case aplat(CGFloat)
    /// Surface colorée transparente.
    case aplatAccent
    /// Surface couleur papier, qui cache ce qui est derrière.
    case papier

    var estSurface: Bool {
        switch self {
        case .aplat, .aplatAccent, .papier: return true
        case .trait, .contour, .construction, .accent, .hachure: return false
        }
    }
}

struct Trace {
    var forme: Forme
    var encre: Encre
}

struct Etiquette {
    var texte: String
    var position: CGPoint
}

struct Illustration {
    var description: String
    var traces: [Trace]
    var etiquettes: [Etiquette] = []

    init(_ description: String, _ groupes: [Trace]..., etiquettes: [Etiquette] = []) {
        self.description = description
        self.traces = groupes.flatMap { $0 }
        self.etiquettes = etiquettes
    }

    var cadre: CGRect {
        let points = traces.flatMap(\.forme.points)
        guard let p = points.first else { return .zero }
        var (x0, x1, y0, y1) = (p.x, p.x, p.y, p.y)
        for q in points {
            x0 = min(x0, q.x); x1 = max(x1, q.x)
            y0 = min(y0, q.y); y1 = max(y1, q.y)
        }
        return CGRect(x: x0, y: y0, width: x1 - x0, height: y1 - y0)
    }

    /// Le modèle, sans ses étiquettes, ramené à la taille et à la place du dessin de l'élève.
    /// On peut ainsi comparer les proportions même si le dessin est plus petit ou décalé.
    func ajustee(sur dessin: CGRect) -> Illustration {
        let origine = cadre
        guard origine.width > 0, origine.height > 0, dessin.width > 0, dessin.height > 0 else { return self }
        let echelle = ((dessin.width / origine.width) * (dessin.height / origine.height)).squareRoot()
        var copie = self
        copie.etiquettes = []
        copie.traces = traces.map { trace in
            Trace(forme: .ligne(trace.forme.points.map {
                CGPoint(x: dessin.midX + ($0.x - origine.midX) * echelle,
                        y: dessin.midY + ($0.y - origine.midY) * echelle)
            }), encre: trace.encre)
        }
        return copie
    }
}

// MARK: Outils de construction

extension Forme {
    static func arrondi(_ a: (CGFloat, CGFloat), _ b: (CGFloat, CGFloat),
                        _ c: (CGFloat, CGFloat), _ d: (CGFloat, CGFloat)) -> Forme {
        .courbe(CGPoint(x: a.0, y: a.1), CGPoint(x: b.0, y: b.1),
                CGPoint(x: c.0, y: c.1), CGPoint(x: d.0, y: d.1))
    }

    static func rectangle(_ x: CGFloat, _ y: CGFloat, _ l: CGFloat, _ h: CGFloat) -> Forme {
        .trait((x, y), (x + l, y), (x + l, y + h), (x, y + h), (x, y))
    }

    /// Ligne souple passant par tous les points.
    static func souple(ferme: Bool = false, _ c: (CGFloat, CGFloat)...) -> Forme {
        let p = c.map { CGPoint(x: $0.0, y: $0.1) }
        let n = p.count
        func point(_ i: Int) -> CGPoint { ferme ? p[(i + n) % n] : p[max(0, min(n - 1, i))] }
        var sortie: [CGPoint] = []
        for i in 0..<(ferme ? n : n - 1) {
            let a = point(i - 1), b = point(i), c = point(i + 1), d = point(i + 2)
            func melange(_ t: CGFloat, _ a: CGFloat, _ b: CGFloat, _ c: CGFloat, _ d: CGFloat) -> CGFloat {
                let lineaire = (c - a) * t
                let carre = (2 * a - 5 * b + 4 * c - d) * t * t
                let cube = (3 * b - a - 3 * c + d) * t * t * t
                return (2 * b + lineaire + carre + cube) / 2
            }
            for k in 0..<12 {
                let t = CGFloat(k) / 12
                sortie.append(CGPoint(x: melange(t, a.x, b.x, c.x, d.x), y: melange(t, a.y, b.y, c.y, d.y)))
            }
        }
        sortie.append(ferme ? p[0] : p[n - 1])
        return .ligne(sortie)
    }

    static func vague(_ x: CGFloat, _ y: CGFloat, longueur: CGFloat, hauteur: CGFloat, bosses: Int) -> Forme {
        .ligne((0...bosses * 24).map { i in
            let t = CGFloat(i) / CGFloat(bosses * 24)
            return CGPoint(x: x + longueur * t, y: y - hauteur * sin(t * CGFloat(bosses) * 2 * .pi))
        })
    }

    /// Partie dans l'ombre d'une boule. `angle` indique le côté opposé à la lumière,
    /// `bord` va de -1 (toute la boule) à 1 (rien).
    static func ombreBoule(_ c: CGPoint, rayon r: CGFloat, angle: CGFloat, bord: CGFloat) -> Forme {
        func tourner(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
            CGPoint(x: c.x + x * cos(angle) - y * sin(angle), y: c.y + x * sin(angle) + y * cos(angle))
        }
        let angles = (0...40).map { -CGFloat.pi / 2 + CGFloat($0) / 40 * .pi }
        return .ligne(angles.map { tourner(r * cos($0), r * sin($0)) }
            + angles.reversed().map { tourner(bord * r * cos($0), r * sin($0)) })
    }
}

extension Trace {
    static func traits(_ formes: Forme...) -> [Trace] { formes.map { Trace(forme: $0, encre: .trait) } }
    static func legers(_ formes: Forme...) -> [Trace] { formes.map { Trace(forme: $0, encre: .construction) } }
    static func accents(_ formes: Forme...) -> [Trace] { formes.map { Trace(forme: $0, encre: .accent) } }
    static func gris(_ valeur: CGFloat, _ forme: Forme) -> [Trace] { [Trace(forme: forme, encre: .aplat(valeur))] }

    /// Une forme opaque : elle cache ce qui est derrière elle.
    static func pleine(_ forme: Forme) -> [Trace] {
        [Trace(forme: forme, encre: .papier), Trace(forme: forme, encre: .trait)]
    }

    /// Plusieurs formes réunies en une seule silhouette, sans les traits intérieurs.
    static func silhouette(_ formes: Forme...) -> [Trace] {
        formes.map { Trace(forme: $0, encre: .contour) } + formes.map { Trace(forme: $0, encre: .papier) }
    }

    /// Hachures parallèles limitées à une zone.
    static func hachures(angle: CGFloat, pas: CGFloat, dans zone: (CGPoint) -> Bool) -> [Trace] {
        let centre = CGPoint(x: Page.taille.width / 2, y: Page.taille.height / 2)
        var sortie: [Trace] = []
        var decalage: CGFloat = -640
        while decalage <= 640 {
            var debut: CGPoint?, fin: CGPoint?
            func fermer() {
                if let a = debut, let b = fin, hypot(a.x - b.x, a.y - b.y) > 8 {
                    sortie.append(Trace(forme: .ligne([a, b]), encre: .hachure))
                }
                debut = nil
                fin = nil
            }
            for i in -320...320 {
                let s = CGFloat(i) * 2
                let p = CGPoint(x: centre.x + s * cos(angle) - decalage * sin(angle),
                                y: centre.y + s * sin(angle) + decalage * cos(angle))
                if zone(p) {
                    if debut == nil { debut = p }
                    fin = p
                } else {
                    fermer()
                }
            }
            fermer()
            decalage += pas
        }
        return sortie
    }
}
