import Foundation

/// Objets de précision (ados et adultes).
extension Galerie {
    static let violon: [Trace] = {
        let hautCaisse = Forme.souple((500, 312), (550, 316), (598, 340), (610, 385), (598, 425), (622, 448))
        let taille = Forme.souple((622, 448), (586, 470), (572, 505), (586, 545), (636, 560))
        let basCaisse = Forme.souple((636, 560), (630, 590), (650, 630), (628, 690), (565, 720), (500, 724))
        let caisse = symetrique([hautCaisse, taille, basCaisse])
        var t = Trace.pleine(caisse)
        let filet: [CGPoint] = caisse.points.map { CGPoint(x: 500 + ($0.x - 500) * 0.93, y: 520 + ($0.y - 520) * 0.95) }
        t += Trace.fins(.ligne(filet))
        t += Trace.hachurer(.souple(ferme: true, (640, 640), (620, 685), (565, 712), (520, 716), (575, 690), (612, 650)), angle: 2.3, pas: 8)
        t += Trace.hachurer(.souple(ferme: true, (560, 325), (596, 345), (603, 385), (592, 420), (585, 385), (580, 350)), angle: 2.3, pas: 8)
        // Ouïes en forme de f.
        var ouie = Trace.pleine(Tube(.souple((548, 482), (560, 470), (566, 484), (556, 515), (550, 545), (560, 566), (572, 556)), rayons: [4, 2, 4, 6, 4, 2, 4]).contour)
        ouie += Trace.traits(.trait((548, 520), (562, 516)), .rond(551, 484, 6, 6), .rond(569, 555, 6, 6))
        t += symetrie(ouie)
        // Tête : cheviller et volute.
        t += Trace.pleine(.souple(ferme: true, (500, 30), (530, 42), (528, 72), (516, 95), (516, 150), (484, 150), (484, 95), (472, 72), (470, 42)))
        t += symetrie(Trace.traits(.souple((513, 52), (520, 60), (528, 52), (522, 40), (508, 40), (503, 56), (512, 74))))
        let chevilles: [Couple] = [(516, 98), (516, 128)]
        for (x, y) in chevilles {
            t += symetrie(Trace.pleine(.ligne([CGPoint(x: x, y: y - 4), CGPoint(x: x + 24, y: y - 6), CGPoint(x: x + 24, y: y + 6), CGPoint(x: x, y: y + 4)])) + Trace.pleine(.rond(x + 33, y, 12, 10)))
        }
        let touche = ligne([(485, 150), (515, 150), (530, 470), (470, 470), (485, 150)])
        t += Trace.pleine(touche) + Trace.gris(0.72, touche) + Trace.traits(touche)
        let cordier = ligne([(476, 590), (524, 590), (512, 700), (488, 700), (476, 590)])
        t += Trace.pleine(cordier) + Trace.gris(0.72, cordier) + Trace.traits(cordier)
        t += Trace.pleine(.souple(ferme: true, (462, 545), (470, 526), (500, 520), (530, 526), (538, 545), (525, 540), (500, 536), (475, 540)))
        for i in 0..<4 {
            let k: CGFloat = CGFloat(i) - 1.5
            t += [Trace(forme: .trait((500 + k * 7, 152), (500 + k * 14, 524), (500 + k * 12, 598)), encre: .papier)]
            t += Trace.fins(.trait((500 + k * 7, 152), (500 + k * 14, 524), (500 + k * 12, 598)))
        }
        // Archet
        let baguette = Tube(.souple((770, 55), (752, 280), (738, 480), (715, 715)), rayons: [4, 5, 5, 6])
        t += Trace.pleine(baguette.contour) + Trace.traits(.trait((768, 62), (795, 72), (766, 82)))
        for d in [CGFloat(0), 4, 8] { t += Trace.fins(.trait((793 - d, 74), (752 - d, 655))) }
        t += Trace.pleine(ligne([(722, 640), (756, 646), (752, 690), (718, 688), (722, 640)])) + Trace.traits(.rond(736, 667, 7, 7))
        return t
    }()

    static let horlogerie: [Trace] = {
        /// Roue dentée. `phase` est l'angle d'une dent.
        func roue(_ x: CGFloat, _ y: CGFloat, _ r: CGFloat, _ n: Int, _ phase: CGFloat, bras: Int) -> [Trace] {
            let pas: CGFloat = 2 * CGFloat.pi / CGFloat(n)
            let profil: [Couple] = [(-0.36, -8), (-0.17, 8), (0.17, 8), (0.36, -8)]
            func q(_ d: CGFloat, _ a: CGFloat) -> CGPoint { CGPoint(x: x + d * cos(a), y: y + d * sin(a)) }
            var bord: [CGPoint] = []
            for i in 0..<n {
                for (u, d) in profil { bord.append(q(r + d, phase + (CGFloat(i) + u) * pas)) }
            }
            var t = Trace.pleine(.ligne(bord + [bord[0]])) + Trace.fins(.rond(x, y, r - 14, r - 14))
            let dehors: CGFloat = r * 0.78, dedans: CGFloat = r * 0.3
            for i in 0..<bras {
                let a0: CGFloat = phase + (CGFloat(i) + 0.1) / CGFloat(bras) * 2 * CGFloat.pi
                let a1: CGFloat = phase + (CGFloat(i) + 0.9) / CGFloat(bras) * 2 * CGFloat.pi
                var vide: [CGPoint] = []
                for k in 0...12 { vide.append(q(dehors, a0 + (a1 - a0) * CGFloat(k) / 12)) }
                for k in 0...8 { vide.append(q(dedans, a1 - (a1 - a0) * CGFloat(k) / 8 + 0.12)) }
                let forme = Forme.ligne(vide + [vide[0]])
                t += Trace.gris(0.3, forme) + Trace.traits(forme) + Trace.hachurer(forme, angle: 0.8, pas: 10)
            }
            let vis: CGFloat = max(9, r * 0.13)
            t += Trace.pleine(.rond(x, y, vis + 6, vis + 6)) + Trace.traits(.rond(x, y, vis, vis))
            return t + Trace.traits(.ligne([q(vis, 0.7), q(vis, 0.7 + CGFloat.pi)]))
        }
        var t = Trace.pleine(.rond(480, 375, 340, 340)) + Trace.traits(.rond(480, 375, 318, 318))
        for i in 0..<60 {
            let a: CGFloat = CGFloat(i) * CGFloat.pi / 30
            let d: CGFloat = i % 5 == 0 ? 294 : 308
            t += Trace.fins(rayon(480, 375, d, 318, a))
        }
        // Chaque roue est placée contre la précédente et ses dents tombent dans les creux.
        struct Roue { var x: CGFloat; var y: CGFloat; var r: CGFloat; var n: Int; var phase: CGFloat; var bras: Int }
        func apres(_ a: Roue, _ angle: CGFloat, _ r: CGFloat, _ n: Int, _ bras: Int) -> Roue {
            let d: CGFloat = a.r + r + 1
            let rang: CGFloat = (angle - a.phase) * CGFloat(a.n) / (2 * CGFloat.pi)
            let phase: CGFloat = angle + CGFloat.pi + (rang + 0.5) * 2 * CGFloat.pi / CGFloat(n)
            return Roue(x: a.x + d * cos(angle), y: a.y + d * sin(angle), r: r, n: n, phase: phase, bras: bras)
        }
        let grande = Roue(x: 385, y: 330, r: 150, n: 40, phase: 0, bras: 5)
        let moyenne = apres(grande, -0.35, 90, 24, 4)
        let petite = apres(moyenne, 1.45, 60, 16, 3)
        let basse = apres(petite, 1.9, 90, 24, 5)
        let pignon = apres(grande, 2.1, 52, 14, 3)
        for r in [pignon, basse, petite, moyenne, grande] { t += roue(r.x, r.y, r.r, r.n, r.phase, bras: r.bras) }
        // Ressort spiral
        t += Trace.traits(.ligne((0...160).map { (i: Int) -> CGPoint in
            let a: CGFloat = CGFloat(i) / 160 * 9 * CGFloat.pi
            let r: CGFloat = 26 + a * 2.6
            return CGPoint(x: 385 + r * cos(a), y: 330 + r * sin(a))
        }))
        return t + Trace.pleine(.rectangle(826, 345, 44, 60)) + Trace.fins(.trait((826, 357), (870, 357)), .trait((826, 369), (870, 369)), .trait((826, 381), (870, 381)), .trait((826, 393), (870, 393)))
    }()
}
