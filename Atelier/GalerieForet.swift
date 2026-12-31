import Foundation

/// Végétaux détaillés (ados et adultes).
extension Galerie {
    static let pommeDePin: [Trace] = {
        var t: [Trace] = []
        // Aiguilles et rameau
        for i in 0..<26 {
            let a: CGFloat = CGFloat.pi * (1.04 + CGFloat(i) / 25 * 0.92)
            let l: CGFloat = 220 + 40 * sin(CGFloat(i * 3))
            let bout: Couple = (500 + l * 1.5 * cos(a), 165 + l * 0.52 * sin(a) + 20)
            let ecart: CGFloat = bout.0 - 500
            let c1: Couple = (500 + ecart * 0.4, 85), c2: Couple = (500 + ecart * 0.8, bout.1 - 12)
            t += Trace.fins(.arrondi((500, 120), c1, c2, bout))
        }
        t += Trace.pleine(Tube(.souple((500, 185), (495, 120), (470, 70), (425, 35)), rayons: [15, 13, 12, 13]).contour)
        t += Trace.pleine(.souple(ferme: true, (500, 160), (610, 220), (650, 370), (610, 560), (500, 700), (390, 560), (350, 370), (390, 220)))
        // La pomme pend : les écailles du haut recouvrent celles du bas.
        for rang in (0..<13).reversed() {
            let v: CGFloat = CGFloat(rang) / 12
            let y: CGFloat = 215 + v * 430
            let demi: CGFloat = 126 * pow(sin(CGFloat.pi * (0.13 + v * 0.82)), 0.7)
            let n = max(1, Int(demi / 27))
            var ordre: [Int] = Array(-n...n)
            ordre.sort { abs($0) > abs($1) }
            for i in ordre {
                // Vers les bords, les écailles tournent et se resserrent.
                let u: CGFloat = (CGFloat(i) + (rang % 2 == 0 ? 0 : 0.5)) / (CGFloat(n) + 0.5)
                let a: CGFloat = u * CGFloat.pi / 2
                let x: CGFloat = 500 + demi * sin(a)
                let l: CGFloat = (15 + demi * 0.17) * (0.5 + 0.5 * cos(a)), h: CGFloat = 34 + demi * 0.17
                let s: CGFloat = sin(a) * 15
                let haut: CGFloat = y - h * 0.5, milieu: CGFloat = y + h * 0.12, bas: CGFloat = y + h * 0.5
                let e1: Couple = (x - l * 0.4, haut), e2: Couple = (x + l * 0.4, haut)
                let e3: Couple = (x + l + s * 0.4, milieu), e4: Couple = (x + l * 0.45 + s, bas)
                let e5: Couple = (x - l * 0.45 + s, bas), e6: Couple = (x - l + s * 0.4, milieu)
                let ecaille = Forme.souple(ferme: true, e1, e2, e3, e4, e5, e6)
                t += Trace.pleine(ecaille)
                t += Trace.fins(.trait((x - l * 0.8 + s * 0.5, y + h * 0.16), (x + s * 0.7, y + h * 0.24), (x + l * 0.8 + s * 0.5, y + h * 0.16)))
                t += Trace.traits(.rond(x + s * 0.8, y + h * 0.33, 3.5, 2.5))
                for k in -1...1 { t += Trace.fins(.trait((x + CGFloat(k) * l * 0.22, y - h * 0.3), (x + CGFloat(k) * l * 0.4 + s * 0.4, y + h * 0.08))) }
            }
        }
        return t
    }()

    static let arbre: [Trace] = {
        var tubes: [Forme] = []
        var rameaux: [Trace] = []
        /// Une branche et ses ramifications. `graine` varie les angles sans hasard.
        func branche(_ a: CGPoint, _ angle: CGFloat, _ l: CGFloat, _ r: CGFloat, _ niveau: Int, _ graine: Int) {
            let courbure: CGFloat = 0.16 * sin(CGFloat(graine) * 2.3)
            let m = CGPoint(x: a.x + l * 0.5 * cos(angle + courbure), y: a.y + l * 0.5 * sin(angle + courbure))
            let b = CGPoint(x: a.x + l * cos(angle), y: a.y + l * sin(angle))
            let axe = Forme.souple((a.x, a.y), (m.x, m.y), (b.x, b.y))
            if r > 2.6 {
                tubes.append(Tube(axe, rayons: [r, r * 0.78, r * 0.68]).contour)
            } else {
                rameaux.append(Trace(forme: axe, encre: r > 1.5 ? .trait : .hachure))
            }
            if niveau == 0 { return }
            let alea: CGFloat = sin(CGFloat(graine) * 1.7)
            let ouverture: CGFloat = 0.36 + 0.1 * alea
            let gauche: CGFloat = angle - ouverture, droite: CGFloat = angle + ouverture * 0.92
            branche(b, gauche, l * (0.79 + 0.06 * alea), r * 0.67, niveau - 1, graine * 2 + 1)
            branche(b, droite, l * (0.79 - 0.06 * alea), r * 0.63, niveau - 1, graine * 2 + 2)
            if niveau > 1 && graine % 3 != 1 {
                let cote: CGFloat = graine % 2 == 0 ? 0.75 : -0.75
                branche(m, angle + cote, l * 0.55, r * 0.36, max(0, niveau - 3), graine + 40)
            }
        }
        branche(CGPoint(x: 490, y: 560), -1.55, 125, 32, 7, 1)
        let tronc = Forme.souple(ferme: true, (456, 565), (524, 565), (532, 620), (560, 660), (640, 690), (560, 688), (500, 700), (430, 688), (330, 694), (420, 660), (450, 620))
        tubes.append(tronc)
        var t = rameaux
        t += tubes.map { Trace(forme: $0, encre: .contour) }
        t += tubes.map { Trace(forme: $0, encre: .papier) }
        for i in 0..<8 {
            let x: CGFloat = 466 + CGFloat(i) * 7.5
            let ecart: CGFloat = (x - 490) * 0.5
            t += Trace.fins(.souple((x + 1, 470 + CGFloat(i * 5 % 4) * 14), (x + 3, 550), (x + ecart * 0.5, 610), (x + ecart * 2.2, 668)))
        }
        t += Trace.hachurer(ligne([(508, 460), (518, 470), (524, 570), (530, 620), (555, 662), (520, 670), (508, 600)]), angle: 0.5, pas: 8)
        t += Trace.traits(.souple((60, 700), (200, 688), (330, 694)), .souple((640, 690), (780, 682), (940, 696)))
        for i in 0..<16 {
            let x: CGFloat = 90 + CGFloat(i) * 54
            if x > 300 && x < 660 { continue }
            t += Trace.fins(.trait((x, 692), (x - 6, 672)), .trait((x + 6, 692), (x + 9, 666)), .trait((x + 12, 692), (x + 22, 676)))
        }
        return t
    }()
}
