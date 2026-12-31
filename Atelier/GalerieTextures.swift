import Foundation

/// Plumes et textures (ados et adultes).
extension Galerie {
    static let grandDuc: [Trace] = {
        /// Plume qui pend, avec sa tige et ses barbes.
        func plume(_ x: CGFloat, _ y: CGFloat, _ l: CGFloat, _ h: CGFloat, _ penche: CGFloat) -> [Trace] {
            let bas: CGFloat = x + penche
            var r = Trace.pleine(.souple(ferme: true, (x, y), (x + l, y + h * 0.3), (bas + l * 0.8, y + h * 0.75), (bas, y + h), (bas - l * 0.8, y + h * 0.75), (x - l, y + h * 0.3)))
            r += Trace.fins(.trait((x, y + h * 0.35), (bas, y + h * 0.92)))
            for k in 0..<3 {
                let v: CGFloat = y + h * (0.52 + CGFloat(k) * 0.13), c: CGFloat = x + penche * 0.6
                r += Trace.fins(.trait((c - l * 0.55, v - 5), (c, v + 4), (c + l * 0.55, v - 5)))
            }
            return r
        }
        var t: [Trace] = []
        for i in -2...2 { t += plume(500 + CGFloat(i) * 32, 560, 24, 170 - abs(CGFloat(i)) * 12, CGFloat(i) * 5) }
        // Branche
        t += Trace.pleine(.souple(ferme: true, (120, 640), (300, 622), (520, 632), (700, 615), (890, 600), (885, 640), (700, 655), (520, 672), (300, 662), (125, 672)))
        for i in 0..<9 {
            let x: CGFloat = 150 + CGFloat(i) * 78
            t += Trace.fins(.souple((x, 652 - CGFloat(i) * 2.5), (x + 30, 644 - CGFloat(i) * 2), (x + 60, 650 - CGFloat(i) * 3)))
        }
        let corps = Forme.souple(ferme: true, (500, 230), (620, 280), (680, 400), (650, 540), (570, 640), (500, 655), (430, 640), (350, 540), (320, 400), (380, 280))
        t += Trace.pleine(corps)
        // Du bas vers le haut : chaque rangée recouvre celle du dessous.
        for rang in (0..<8).reversed() {
            let y: CGFloat = 300 + CGFloat(rang) * 38
            for i in -4...4 {
                let x: CGFloat = 500 + CGFloat(i) * 42 + (rang % 2 == 0 ? 0 : 21)
                if interieur(corps, CGPoint(x: x - 22, y: y + 50)) && interieur(corps, CGPoint(x: x + 22, y: y + 50)) { t += plume(x, y, 23, 62, 0) }
            }
        }
        var aile: [Trace] = []
        for i in (0..<6).reversed() {
            let k: CGFloat = CGFloat(i)
            aile += plume(668 - k * 5, 330 + k * 40, 27 - k * 1.5, 130 + k * 4, -12 - k * 4)
        }
        aile += plume(645, 300, 34, 110, 14)
        aile += Trace.pleine(.rond(545, 645, 14, 24)) + Trace.pleine(.rond(570, 642, 14, 24)) + Trace.pleine(.rond(520, 647, 14, 24))
        t += symetrie(aile)
        // Tête
        t += symetrie(Trace.pleine(.souple(ferme: true, (560, 130), (615, 60), (680, 20), (665, 90), (630, 180))) + Trace.fins(.trait((585, 140), (665, 38)), .trait((605, 150), (660, 75))))
        t += Trace.pleine(.souple(ferme: true, (500, 105), (590, 112), (650, 170), (655, 250), (600, 325), (500, 350), (400, 325), (345, 250), (350, 170), (410, 112)))
        var oeil: [Trace] = []
        for i in 0..<44 {
            let a: CGFloat = CGFloat(i) / 44 * 2 * CGFloat.pi
            let l: CGFloat = 74 + 6 * sin(CGFloat(i * 5))
            oeil += Trace.fins(rayon(572, 215, 47, l, a))
        }
        oeil += Trace.pleine(.rond(572, 215, 43, 43)) + Trace.traits(.rond(572, 215, 36, 36))
        for i in 0..<24 {
            let a: CGFloat = CGFloat(i) / 24 * 2 * CGFloat.pi
            oeil += Trace.fins(rayon(572, 215, 23, 33, a))
        }
        oeil += Trace.gris(0.95, .rond(572, 215, 20, 20)) + Trace.traits(.souple((512, 190), (550, 165), (600, 158), (645, 170)))
        t += symetrie(oeil)
        t += [Trace(forme: .rond(579, 207, 6, 6), encre: .papier), Trace(forme: .rond(435, 207, 6, 6), encre: .papier)]
        let bec = Forme.souple(ferme: true, (500, 225), (520, 248), (514, 280), (500, 305), (486, 280), (480, 248))
        t += Trace.pleine(bec) + Trace.gris(0.5, bec) + Trace.traits(bec)
        for i in 0..<5 {
            let k: CGFloat = CGFloat(i)
            t += symetrie(Trace.fins(.trait((504 + k * 7, 125 + k * 3), (502 + k * 4, 165 + k * 2)), .trait((522 + k * 12, 318 - k * 4), (518 + k * 10, 338 - k * 5))))
        }
        return t
    }()

    static let plume: [Trace] = {
        let axe = Forme.souple((130, 690), (230, 590), (380, 460), (540, 330), (700, 200), (850, 80))
        let p = axe.points
        let debut = 12, fin = p.count - 1
        /// Extrémité de la barbe partant du point `i`, d'un côté ou de l'autre.
        func bout(_ i: Int, _ cote: CGFloat) -> CGPoint {
            let u: CGFloat = CGFloat(i - debut) / CGFloat(fin - debut)
            let a = p[max(0, i - 1)], b = p[min(fin, i + 1)]
            let n: CGFloat = max(1, hypot(b.x - a.x, b.y - a.y))
            let dx: CGFloat = (b.x - a.x) / n, dy: CGFloat = (b.y - a.y) / n
            let profil: CGFloat = sin(CGFloat.pi * pow(u, 0.6))
            let large: CGFloat = (cote < 0 ? 70 : 105) * profil + 4
            let avance: CGFloat = 78 * (1 - u * 0.75)
            return CGPoint(x: p[i].x + dx * avance - dy * cote * large, y: p[i].y + dy * avance + dx * cote * large)
        }
        var t: [Trace] = []
        for cote in [CGFloat(-1), 1] {
            // Quelques barbes écartées cassent la régularité du bord.
            let fentes: Set<Int> = cote < 0 ? [24, 41] : [19, 33, 47]
            var bord: [CGPoint] = [p[debut]]
            for i in debut...fin {
                if fentes.contains(i) {
                    let e = bout(i, cote)
                    bord.append(CGPoint(x: p[i].x + (e.x - p[i].x) * 0.45, y: p[i].y + (e.y - p[i].y) * 0.45))
                } else {
                    bord.append(bout(i, cote))
                }
            }
            t += Trace.traits(.ligne(bord))
            for i in debut..<fin where !fentes.contains(i) {
                for demi in 0..<2 {
                    let k: CGFloat = CGFloat(demi) / 2
                    let a = CGPoint(x: p[i].x + (p[i + 1].x - p[i].x) * k, y: p[i].y + (p[i + 1].y - p[i].y) * k)
                    let e0 = bout(i, cote), e1 = bout(i + 1, cote)
                    let e = CGPoint(x: e0.x + (e1.x - e0.x) * k, y: e0.y + (e1.y - e0.y) * k)
                    if fentes.contains(i + 1) && demi == 1 { continue }
                    let vx: CGFloat = e.x - a.x, vy: CGFloat = e.y - a.y
                    let courbure: CGFloat = 0.1 * cote
                    let cx: CGFloat = a.x + vx * 0.5 - vy * courbure
                    let cy: CGFloat = a.y + vy * 0.5 + vx * courbure
                    let c = CGPoint(x: cx, y: cy)
                    t += Trace.fins(.courbe(a, c, c, e))
                }
            }
        }
        // Duvet à la base, puis la tige par-dessus.
        for i in 0..<10 {
            let q = p[6 + i / 2]
            let cote: CGFloat = i % 2 == 0 ? 1 : -1
            let k: CGFloat = CGFloat(i) * 5
            t += Trace.fins(.souple((q.x, q.y), (q.x + cote * (18 + k * 0.4), q.y + cote * 22), (q.x + cote * (45 + k * 0.5) - 6, q.y + cote * 30 + 8)))
        }
        return t + Trace.pleine(Tube(axe, rayons: [7, 7, 5, 4, 2, 1]).contour)
    }()
}
