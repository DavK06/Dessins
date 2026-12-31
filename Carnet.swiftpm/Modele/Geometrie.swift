import Foundation

/// Toutes les formes sont décrites sur une page logique fixe : les dessins et
/// les guides restent alignés quelle que soit la taille ou l'orientation de l'écran.
enum Page {
    static let taille = CGSize(width: 1000, height: 750)
}

enum Forme {
    case ellipse(centre: CGPoint, rayonX: CGFloat, rayonY: CGFloat)
    /// Segments droits reliant les points.
    case ligne([CGPoint])
    /// Courbe de Bézier cubique.
    case courbe(CGPoint, CGPoint, CGPoint, CGPoint)

    static func rond(_ x: CGFloat, _ y: CGFloat, _ rx: CGFloat, _ ry: CGFloat) -> Forme {
        .ellipse(centre: CGPoint(x: x, y: y), rayonX: rx, rayonY: ry)
    }

    static func trait(_ coordonnees: (CGFloat, CGFloat)...) -> Forme {
        .ligne(coordonnees.map { CGPoint(x: $0.0, y: $0.1) })
    }

    /// La forme sous forme de points rapprochés, dans l'ordre du geste.
    var points: [CGPoint] {
        switch self {
        case let .ellipse(c, rx, ry):
            // Départ en haut, sens inverse des aiguilles d'une montre.
            return (0...96).map { (i: Int) -> CGPoint in
                let part: CGFloat = CGFloat(i) / 96
                let a: CGFloat = -CGFloat.pi / 2 - part * 2 * CGFloat.pi
                return CGPoint(x: c.x + rx * cos(a), y: c.y + ry * sin(a))
            }
        case let .ligne(p):
            return p
        case let .courbe(a, b, c, d):
            return (0...48).map { (i: Int) -> CGPoint in
                let t: CGFloat = CGFloat(i) / 48
                let u: CGFloat = 1 - t
                let ka: CGFloat = u * u * u
                let kb: CGFloat = 3 * u * u * t
                let kc: CGFloat = 3 * u * t * t
                let kd: CGFloat = t * t * t
                // Calcul découpé : en une seule expression, Swift met trop de temps à l'analyser.
                var x: CGFloat = ka * a.x
                x += kb * b.x
                x += kc * c.x
                x += kd * d.x
                var y: CGFloat = ka * a.y
                y += kb * b.y
                y += kc * c.y
                y += kd * d.y
                return CGPoint(x: x, y: y)
            }
        }
    }
}

enum Geometrie {
    /// Distance d'un point au segment [a, b].
    static func distance(_ p: CGPoint, _ a: CGPoint, _ b: CGPoint) -> CGFloat {
        let dx = b.x - a.x, dy = b.y - a.y
        let longueur2 = dx * dx + dy * dy
        guard longueur2 > 0 else { return hypot(p.x - a.x, p.y - a.y) }
        let produit: CGFloat = (p.x - a.x) * dx + (p.y - a.y) * dy
        let t: CGFloat = max(0, min(1, produit / longueur2))
        return hypot(p.x - (a.x + t * dx), p.y - (a.y + t * dy))
    }

    /// Distance d'un point à une ligne brisée.
    static func distance(_ p: CGPoint, a ligne: [CGPoint]) -> CGFloat {
        guard let premier = ligne.first else { return .infinity }
        var meilleure = hypot(p.x - premier.x, p.y - premier.y)
        for (a, b) in zip(ligne, ligne.dropFirst()) {
            meilleure = min(meilleure, distance(p, a, b))
        }
        return meilleure
    }
}
