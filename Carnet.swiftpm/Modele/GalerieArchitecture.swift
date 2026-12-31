import Foundation

/// Perspective (ados et adultes).
extension Galerie {
    static let nef: [Trace] = {
        // Perspective à un point de fuite : tout se divise par la distance z.
        let x0: CGFloat = 500, y0: CGFloat = 430
        func p(_ x: CGFloat, _ h: CGFloat, _ z: CGFloat) -> CGPoint { CGPoint(x: x0 + x / z, y: y0 + h / z) }
        func z(_ i: Int) -> CGFloat { 1 + CGFloat(i) * 0.6 }
        /// Arc brisé d'une travée, de demi-largeur `l`.
        func arche(_ l: CGFloat, _ sommet: CGFloat, _ z: CGFloat) -> [CGPoint] {
            let montee = Forme.courbe(p(-l, -130, z), p(-l, -270, z), p(-l * 0.5, sommet + 50, z), p(0, sommet, z)).points
            let descente = Forme.courbe(p(0, sommet, z), p(l * 0.5, sommet + 50, z), p(l, -270, z), p(l, -130, z)).points
            return [p(-l, 285, z)] + montee + descente + [p(l, 285, z)]
        }
        var t: [Trace] = []
        let derniere = 7
        for i in -2...2 { t += Trace.fins(.ligne([p(CGFloat(i) * 172, 285, 1), p(CGFloat(i) * 172, 285, z(derniere))])) }
        t += Trace.fins(.ligne([p(-430, 285, 1), p(-430, 285, z(derniere))]), .ligne([p(430, 285, 1), p(430, 285, z(derniere))]))
        for i in 0..<derniere {
            let a = z(i), b = z(i + 1), m: CGFloat = (z(i) + z(i + 1)) / 2
            t += Trace.fins(.ligne([p(-430, 285, a), p(430, 285, a)]), .ligne([p(-430, 285, m), p(430, 285, m)]))
            // Grandes arcades et fenêtres hautes des deux murs.
            func mur(_ bas: CGFloat, _ naissance: CGFloat, _ sommet: CGFloat, _ marge: CGFloat) -> Forme {
                let d: CGFloat = a + (b - a) * marge, f: CGFloat = b - (b - a) * marge
                let q: CGFloat = (naissance + sommet * 2) / 3
                let cote1 = Forme.courbe(p(430, naissance, d), p(430, q, d), p(430, sommet, d + (m - d) * 0.5), p(430, sommet, m)).points
                let cote2 = Forme.courbe(p(430, sommet, m), p(430, sommet, f - (f - m) * 0.5), p(430, q, f), p(430, naissance, f)).points
                return .ligne([p(430, bas, d)] + cote1 + cote2 + [p(430, bas, f), p(430, bas, d)])
            }
            let arcade = mur(285, 90, -20, 0.2), fenetre = mur(-75, -150, -215, 0.3)
            t += symetrie(Trace.gris(0.5, arcade) + Trace.traits(arcade) + Trace.traits(fenetre) + Trace.fins(.ligne([p(430, -75, m), p(430, -212, m)]), .ligne([p(430, -48, a), p(430, -48, b)])))
            // Croisée d'ogives : deux nervures qui se croisent à la clé de voûte.
            let cle = p(0, -385, m)
            for (z1, z2) in [(a, b), (b, a)] {
                let n1 = Forme.courbe(p(-430, -130, z1), p(-420, -270, z1), p(-200, -365, (z1 + m) / 2), cle).points
                let n2 = Forme.courbe(cle, p(200, -365, (z2 + m) / 2), p(420, -270, z2), p(430, -130, z2)).points
                t += Trace.fins(.ligne(n1 + n2))
            }
        }
        for i in 0...derniere {
            t += Trace.traits(.ligne(arche(430, -395, z(i))), .ligne(arche(398, -362, z(i))))
            let chapiteau: [Forme] = [.ligne([p(388, -130, z(i)), p(440, -130, z(i))]), .ligne([p(388, -112, z(i)), p(440, -112, z(i))]), .ligne([p(388, 262, z(i)), p(440, 262, z(i))])]
            for c in chapiteau { t += symetrie([Trace(forme: c, encre: .trait)]) }
            t += symetrie(Trace.fins(.ligne([p(414, -110, z(i)), p(414, 260, z(i))])))
        }
        // Mur du fond
        let f = z(derniere)
        let rose = p(0, -190, f)
        t += Trace.traits(.rond(rose.x, rose.y, 22, 22), .rond(rose.x, rose.y, 8, 8))
        for i in 0..<8 {
            let a: CGFloat = CGFloat(i) * CGFloat.pi / 4
            t += Trace.fins(rayon(rose.x, rose.y, 8, 22, a))
        }
        for x in [CGFloat(-190), 0, 190] {
            let q = p(x, 0, f)
            t += Trace.traits(.trait((q.x - 9, y0 + 30), (q.x - 9, y0 - 2), (q.x, y0 - 18), (q.x + 9, y0 - 2), (q.x + 9, y0 + 30), (q.x - 9, y0 + 30)))
        }
        return t
    }()
}
