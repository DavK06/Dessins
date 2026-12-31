import Foundation

/// Un passage de l'estompe : dit à quel point chaque endroit a été frotté.
struct Frottement {
    let rayon: CGFloat
    let cadre: CGRect
    /// Points du geste, rangés par case pour ne comparer que les voisins.
    private var cases: [Int: [CGPoint]] = [:]

    init(_ geste: [CGPoint], rayon: CGFloat) {
        self.rayon = rayon
        var x0: CGFloat = .infinity, y0: CGFloat = .infinity
        var x1: CGFloat = -.infinity, y1: CGFloat = -.infinity
        var dernier: CGPoint?
        for p in geste {
            // Des points plus serrés n'apportent rien.
            if let d = dernier, hypot(p.x - d.x, p.y - d.y) < rayon / 4 { continue }
            dernier = p
            x0 = min(x0, p.x); y0 = min(y0, p.y)
            x1 = max(x1, p.x); y1 = max(y1, p.y)
            cases[Frottement.cle(p, rayon, 0, 0), default: []].append(p)
        }
        cadre = dernier == nil ? .null : CGRect(x: x0 - rayon, y: y0 - rayon, width: x1 - x0 + 2 * rayon, height: y1 - y0 + 2 * rayon)
    }

    private static func cle(_ p: CGPoint, _ rayon: CGFloat, _ dx: Int, _ dy: Int) -> Int {
        let colonne = Int((p.x / rayon).rounded(.down)) + dx
        let ligne = Int((p.y / rayon).rounded(.down)) + dy
        return colonne * 100_000 + ligne
    }

    /// De 0 (pas touché) à 1 (au centre du geste).
    func force(en p: CGPoint) -> CGFloat {
        guard cadre.contains(p) else { return 0 }
        var proche: CGFloat = rayon
        for dx in -1...1 {
            for dy in -1...1 {
                for q in cases[Frottement.cle(p, rayon, dx, dy)] ?? [] {
                    proche = min(proche, hypot(p.x - q.x, p.y - q.y))
                }
            }
        }
        let k: CGFloat = 1 - proche / rayon
        return k * k * (3 - 2 * k)
    }

    /// Le trait frotté s'élargit, sans dépasser une limite, même après plusieurs passages.
    static func largeur(_ l: CGFloat, force: CGFloat) -> CGFloat {
        min(max(l, 40), l * (1 + 1.6 * force))
    }

    /// Il pâlit aussi, sans jamais disparaître.
    static func opacite(_ o: CGFloat, force: CGFloat) -> CGFloat {
        max(min(o, 0.12), o * (1 - 0.5 * force))
    }
}
