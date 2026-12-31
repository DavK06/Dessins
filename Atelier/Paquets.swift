import Foundation

/// Modèles envoyés à la demande, dans des fichiers à ouvrir depuis l'application.
enum Demandes {
    typealias P = (CGFloat, CGFloat)
    /// Réunit des formes en une seule silhouette opaque.
    static func fondre(_ f: [Forme]) -> [Trace] { f.map { Trace(forme: $0, encre: .contour) } + f.map { Trace(forme: $0, encre: .papier) } }
    /// Boudin aux deux bouts arrondis.
    static func boudin(_ a: P, _ m: P, _ b: P, _ r: [CGFloat]) -> [Forme] {
        [Tube(.souple(a, m, b), rayons: r).contour, .rond(a.0, a.1, r[0], r[0]), .rond(b.0, b.1, r[r.count - 1], r[r.count - 1])]
    }

    static let axolotl: [Trace] = {
        var t: [Trace] = []
        func patte(_ x: CGFloat, _ y: CGFloat, _ s: CGFloat) -> [Forme] {
            let px: CGFloat = x + s * 34, py: CGFloat = y + 98
            var f = boudin((x, y), (x + s * 24, y + 48), (px, py), [38, 28, 20])
            for (dx, dy) in [(-22, 24), (2, 32), (26, 26), (42, 8)] as [P] { f += boudin((px, py), (px + s * dx * 0.5, py + dy * 0.5), (px + s * dx, py + dy), [11, 10, 9]) }
            return f
        }
        // Nageoire de la queue, patte du fond, puis corps et pattes proches d'un seul contour.
        t += Trace.pleine(.souple(ferme: true, (500, 350), (620, 330), (740, 260), (840, 160), (915, 105), (950, 160), (930, 300), (850, 440), (740, 540), (620, 560)))
        for (a, b) in [((880, 145), (862, 190)), ((925, 195), (880, 235)), ((918, 300), (862, 305)), ((865, 400), (822, 375)), ((800, 225), (806, 262))] as [(P, P)] { t += Trace.fins(.trait(a, b)) }
        t += fondre(patte(690, 520, 1))
        let corps = Tube(.souple((330, 340), (450, 440), (580, 475), (700, 430), (800, 320), (880, 190)), rayons: [95, 112, 104, 78, 42, 10])
        t += fondre([corps.contour, .rond(880, 190, 10, 10)] + patte(610, 560, -1) + patte(430, 545, -1))
        for (x, y) in [(600, 415), (655, 450), (560, 455), (715, 385), (690, 415), (765, 330), (620, 480)] as [P] { t += Trace.traits(.rond(x, y, 8, 8)) }
        // Branchies : une tige courbe et ses franges.
        for s in [CGFloat(-1), 1] {
            for (y0, bx, by) in [(215, 105, -135), (265, 150, -62), (330, 150, 22)] as [(CGFloat, CGFloat, CGFloat)] {
                let a: P = (330 + s * 150, y0), b: P = (330 + s * (150 + bx), y0 + by), n: CGFloat = hypot(bx, by)
                let ux: CGFloat = s * bx / n, uy: CGFloat = by / n
                var f = boudin(a, ((a.0 + b.0) / 2, (a.1 + b.1) / 2 - 10), b, [15, 13, 10])
                for k in 1...5 {
                    let u: CGFloat = 0.2 + CGFloat(k) * 0.15, l: CGFloat = 34 - CGFloat(k) * 2
                    let o: P = (a.0 + (b.0 - a.0) * u, a.1 + (b.1 - a.1) * u - 9 * sin(u * CGFloat.pi))
                    for c in [CGFloat(-1), 1] { let e: P = (o.0 + (ux * 0.55 - uy * c * 0.85) * l, o.1 + (uy * 0.55 + ux * c * 0.85) * l); f += boudin(o, ((o.0 + e.0) / 2, (o.1 + e.1) / 2), e, [7, 7, 6]) }
                }
                t += fondre(f) + Trace.fins(.souple(a, ((a.0 + b.0) / 2, (a.1 + b.1) / 2 - 10), b))
            }
        }
        t += Trace.pleine(.souple(ferme: true, (330, 140), (465, 175), (525, 285), (485, 395), (330, 435), (175, 395), (135, 285), (195, 175)))
        for s in [CGFloat(-1), 1] { t += Trace.gris(0.95, .rond(330 + s * 118, 280, 19, 23)) + [Trace(forme: .rond(323 + s * 118, 271, 7, 8), encre: .papier), Trace(forme: .rond(330 + s * 132, 334, 27, 14), encre: .aplatAccent)] }
        t += Trace.traits(.souple((252, 335), (290, 368), (330, 377), (370, 368), (408, 335)))
        return t + Trace.traits(.rond(95, 560, 22, 22), .rond(150, 480, 13, 13), .rond(70, 465, 9, 9), .souple((180, 722), (400, 710), (640, 720), (900, 710)))
    }()
    static let axolotlConstruction: [Trace] = Trace.accents(.rond(330, 292, 195, 147), .trait((330, 130), (330, 455)), .trait((135, 290), (525, 290)), .rond(560, 465, 155, 112), .souple((330, 340), (450, 440), (580, 475), (700, 430), (800, 320), (880, 190)))

    static let carpe: [Trace] = {
        var t: [Trace] = []
        // Ronds dans l'eau, feuille de nénuphar.
        t += Trace.fins(Galerie.arc(500, 375, 440, 325, 0.52, 0.72), Galerie.arc(500, 375, 440, 325, 0.02, 0.2), Galerie.arc(500, 375, 465, 345, 0.56, 0.68), Galerie.arc(500, 375, 465, 345, 0.06, 0.16))
        let feuille = Forme.ligne(Galerie.arc(840, 150, 110, 95, 0.42, 1.34).points + [CGPoint(x: 840, y: 150)])
        t += Trace.pleine(.ligne(feuille.points + [feuille.points[0]]))
        for i in 0..<9 { let a: CGFloat = 2.95 + CGFloat(i) * 0.62; t += Trace.fins(.trait((840, 150), (840 + 98 * cos(a), 150 + 84 * sin(a)))) }
        // Corps en S, vu de dessus.
        let corps = Tube(.souple((205, 190), (320, 225), (450, 310), (540, 410), (640, 480), (760, 500)), rayons: [44, 76, 92, 76, 46, 18])
        func bord(_ i: Int, _ v: CGFloat) -> CGPoint { let a = corps.gauche[i], b = corps.droite[i]; return CGPoint(x: (a.x + b.x) / 2 + (a.x - b.x) / 2 * v, y: (a.y + b.y) / 2 + (a.y - b.y) / 2 * v) }
        let n = corps.axe.count - 1
        func nageoire(_ p: Forme, _ base: CGPoint, _ bouts: [(CGFloat, CGFloat)]) { t += Trace.pleine(p); for b in bouts { t += Trace.fins(.souple((base.x, base.y), ((base.x * 0.5 + b.0 * 0.5) + 5, (base.y * 0.5 + b.1 * 0.5) - 5), b)) } }
        nageoire(.souple(ferme: true, (350, 165), (420, 90), (520, 60), (560, 100), (520, 175), (430, 225)), CGPoint(x: 395, y: 200), [(440, 95), (490, 75), (535, 85), (545, 125), (510, 165)])
        nageoire(.souple(ferme: true, (285, 285), (220, 340), (190, 430), (235, 465), (310, 430), (370, 345)), CGPoint(x: 325, y: 310), [(215, 365), (200, 420), (230, 450), (275, 440), (320, 405)])
        nageoire(.souple(ferme: true, (560, 350), (620, 320), (670, 335), (660, 380), (605, 415)), CGPoint(x: 580, y: 380), [(620, 332), (655, 345), (645, 380)])
        nageoire(.souple(ferme: true, (480, 455), (465, 520), (495, 560), (540, 540), (560, 480)), CGPoint(x: 520, y: 465), [(478, 520), (500, 545), (535, 525)])
        nageoire(.souple(ferme: true, (735, 480), (820, 420), (915, 410), (940, 440), (870, 500), (935, 585), (900, 625), (810, 590), (740, 520)), CGPoint(x: 750, y: 500), [(850, 420), (905, 420), (920, 445), (865, 480), (870, 520), (915, 580), (890, 605), (830, 585)])
        t += fondre([corps.contour, .ovale(205, 190, 40, 44, angle: 0.3), .rond(760, 500, 18, 18)])
        // Écailles décalées, plus petites vers la queue et les bords.
        func bordFin(_ u: CGFloat, _ v: CGFloat) -> CGPoint {
            let i = min(n - 1, max(0, Int(u))), k: CGFloat = min(1, u - CGFloat(i)), a = bord(i, v), b = bord(i + 1, v)
            return CGPoint(x: a.x + (b.x - a.x) * k, y: a.y + (b.y - a.y) * k)
        }
        // De la queue vers la tête : chaque rangée recouvre la suivante.
        var rangees: [CGFloat] = [], u: CGFloat = CGFloat(n) * 0.25
        while u < CGFloat(n) - 5 {
            rangees.append(u)
            let k = Int(u), h: CGFloat = hypot(corps.gauche[k].x - corps.droite[k].x, corps.gauche[k].y - corps.droite[k].y) / 2
            u += h * 0.27 / max(1, hypot(corps.axe[k + 1].x - corps.axe[k].x, corps.axe[k + 1].y - corps.axe[k].y))
        }
        for (rang, u) in rangees.enumerated().reversed() {
            let suite: CGFloat = rang + 1 < rangees.count ? rangees[rang + 1] - u : 1.5
            for k in 0..<7 {
                let l: CGFloat = 0.27, v: CGFloat = (CGFloat(k) - (rang % 2 == 0 ? 3 : 2.5)) * l
                if abs(v) + l / 2 > 0.96 { continue }
                let a = bordFin(u, v - l / 2), b = bordFin(u, v + l / 2), c = bordFin(u + suite * 1.45, v), d = bordFin(u + suite, v - l * 0.45), e = bordFin(u + suite, v + l * 0.45)
                let f = Forme.souple((a.x, a.y), (d.x, d.y), (c.x, c.y), (e.x, e.y), (b.x, b.y))
                t += [Trace(forme: f, encre: .papier), Trace(forme: f, encre: .hachure)]
            }
        }
        // Taches, puis tête lisse.
        func tache(_ a: CGFloat, _ b: CGFloat, _ v0: CGFloat, _ v1: CGFloat) {
            let p = (0...24).map { (k: Int) -> CGPoint in
                let ang: CGFloat = CGFloat(k) / 24 * 2 * CGFloat.pi, r: CGFloat = 1 + 0.16 * sin(ang * 3) + 0.1 * cos(ang * 5)
                let u: CGFloat = (a + b) / 2 + (b - a) / 2 * cos(ang) * r, v: CGFloat = (v0 + v1) / 2 + (v1 - v0) / 2 * sin(ang) * r
                return bord(min(n, max(0, Int(u * CGFloat(n)))), min(0.97, max(-0.97, v)))
            }
            t += [Trace(forme: .ligne(p), encre: .aplatAccent), Trace(forme: .ligne(p), encre: .aplatAccent)]
        }
        tache(0.3, 0.5, -0.9, 0.5); tache(0.58, 0.74, -0.5, 0.9); tache(0.82, 0.92, -0.8, 0.8); tache(0.05, 0.15, -0.55, 0.55)
        let ouie = [bord(Int(CGFloat(n) * 0.17), 0.98), bord(Int(CGFloat(n) * 0.24), 0.45), bord(Int(CGFloat(n) * 0.25), -0.45), bord(Int(CGFloat(n) * 0.19), -0.98)]
        t += Trace.traits(.souple((ouie[0].x, ouie[0].y), (ouie[1].x, ouie[1].y), (ouie[2].x, ouie[2].y), (ouie[3].x, ouie[3].y)))
        for v in [CGFloat(0.78), -0.78] { let o = bord(Int(CGFloat(n) * 0.07), v); t += Trace.pleine(.rond(o.x, o.y, 11, 11)) + Trace.gris(0.95, .rond(o.x, o.y, 6, 6)) }
        // Barbillons et nageoire du dos.
        t += Trace.traits(.souple((172, 168), (145, 158), (135, 130)), .souple((163, 200), (132, 210), (115, 238)))
        let dos = (0...10).map { bord(Int(CGFloat(n) * (0.36 + 0.03 * CGFloat($0))), 0) }
        t += Trace.traits(.ligne(dos))
        for p in dos.dropFirst().dropLast() { t += Trace.fins(.trait((p.x, p.y), (p.x + 24, p.y - 4))) }
        return t
    }()
    static let carpeConstruction: [Trace] = Trace.accents(.souple((180, 185), (330, 230), (450, 310), (540, 410), (640, 480), (760, 500), (900, 510)), .rond(400, 275, 125, 95), .rond(245, 205, 65, 45), .rond(590, 445, 85, 55), .trait((420, 90), (330, 270), (200, 430)), .trait((910, 415), (750, 500), (910, 610)))

    static let premier: [ModeleAjoute] = [
        ModeleAjoute(id: "axolotl", titre: "L'axolotl", theme: "animaux", niveau: "enfants",
                     conseil: "Commence par la tête, un grand ovale couché. Le corps part derrière et s'affine jusqu'à la queue. Les branchies sont trois petites plumes de chaque côté.",
                     points: texte(axolotl.map(leger)), construction: texte(axolotlConstruction.map(leger))),
        ModeleAjoute(id: "carpe-koi", titre: "La carpe koï", theme: "animaux", niveau: "grands",
                     conseil: "Trace une seule courbe en S : c'est la colonne de la carpe. Pose le corps autour, large devant et fin derrière. Les écailles se décalent d'une rangée à l'autre et rétrécissent vers la queue.",
                     points: texte(carpe.map(leger)), construction: texte(carpeConstruction.map(leger)))
    ]
    static func leger(_ t: Trace) -> Trace { Trace(forme: .ligne(DessinsCours.alleger(t.forme.points)), encre: t.encre) }
}
