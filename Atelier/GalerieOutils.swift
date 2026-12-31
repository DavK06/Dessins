import Foundation

/// Outils communs aux modèles techniques.
extension Galerie {
    typealias Couple = (CGFloat, CGFloat)

    static func ligne(_ c: [Couple]) -> Forme { .ligne(c.map { CGPoint(x: $0.0, y: $0.1) }) }

    /// Segment dirigé vers le centre (x, y), entre les distances `de` et `a`.
    static func rayon(_ x: CGFloat, _ y: CGFloat, _ de: CGFloat, _ a: CGFloat, _ angle: CGFloat) -> Forme {
        let c: CGFloat = cos(angle), s: CGFloat = sin(angle)
        let debut = CGPoint(x: x + de * c, y: y + de * s)
        let fin = CGPoint(x: x + a * c, y: y + a * s)
        return .ligne([debut, fin])
    }

    /// Traces et leurs reflets par rapport à l'axe vertical de la page.
    static func symetrie(_ t: [Trace]) -> [Trace] {
        t + t.map { Trace(forme: $0.forme.miroir, encre: $0.encre) }
    }

    /// Contour fermé symétrique, à partir de sa moitié droite, de haut en bas.
    static func symetrique(_ moitie: [Forme]) -> Forme {
        let droite: [CGPoint] = moitie.flatMap(\.points)
        let gauche: [CGPoint] = droite.reversed().map { CGPoint(x: 1000 - $0.x, y: $0.y) }
        return .ligne(droite + gauche + [droite[0]])
    }

    static func interieur(_ forme: Forme, _ q: CGPoint) -> Bool {
        let p = forme.points
        var dedans = false
        for (a, b) in zip(p, Array(p.dropFirst()) + [p[0]]) where (a.y <= q.y) != (b.y <= q.y) {
            let x: CGFloat = a.x + (q.y - a.y) / (b.y - a.y) * (b.x - a.x)
            if x > q.x { dedans.toggle() }
        }
        return dedans
    }
}
