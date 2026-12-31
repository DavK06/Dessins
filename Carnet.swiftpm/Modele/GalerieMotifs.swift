import Foundation

/// Symétrie et motifs (9-12 ans).
extension Galerie {
    static let monarque: [Trace] = {
        let haut = Forme.souple(ferme: true, (515, 330), (590, 190), (720, 90), (860, 60), (905, 110), (870, 220), (800, 320), (690, 385), (520, 400))
        let bas = Forme.souple(ferme: true, (515, 400), (640, 395), (760, 430), (815, 520), (780, 620), (690, 680), (610, 640), (550, 540))
        // Les cellules claires se détachent sur l'aile foncée, qui forme les nervures.
        let cellules: [Forme] = [
            .souple(ferme: true, (545, 330), (620, 210), (725, 125), (760, 135), (690, 245), (590, 335)),
            .souple(ferme: true, (775, 135), (815, 120), (800, 185), (735, 255), (712, 245)),
            .souple(ferme: true, (700, 262), (725, 270), (800, 210), (790, 270), (720, 320), (640, 330)),
            .souple(ferme: true, (560, 365), (620, 345), (720, 335), (680, 362), (600, 383)),
            .souple(ferme: true, (545, 415), (630, 412), (700, 440), (690, 480), (620, 465)),
            .souple(ferme: true, (715, 445), (755, 460), (772, 520), (740, 530), (705, 485)),
            .souple(ferme: true, (618, 480), (690, 497), (730, 545), (725, 600), (680, 570)),
            .souple(ferme: true, (545, 435), (600, 475), (665, 575), (670, 635), (625, 605), (570, 520))
        ]
        var aile = Trace.gris(0.75, haut) + Trace.traits(haut) + Trace.gris(0.75, bas) + Trace.traits(bas)
        for c in cellules { aile += Trace.pleine(c) }
        let points: [(CGFloat, CGFloat, CGFloat)] = [(790, 90, 8), (825, 84, 10), (862, 90, 11), (878, 125, 9), (862, 165, 10), (842, 205, 9), (820, 245, 9), (793, 290, 8), (750, 325, 7),
                                                     (792, 500, 8), (795, 540, 9), (783, 580, 9), (760, 615, 9), (728, 642, 9), (692, 657, 8)]
        for (x, y, r) in points { aile.append(Trace(forme: .rond(x, y, r, r), encre: .papier)) }
        aile += Trace.traits(.souple((508, 240), (530, 180), (560, 130), (600, 105)), .rond(606, 101, 9, 7))
        var t = symetrie(aile)
        t += Trace.pleine(.souple(ferme: true, (500, 395), (520, 430), (522, 520), (500, 610), (478, 520), (480, 430)))
        t += Trace.pleine(.rond(500, 340, 27, 65)) + Trace.pleine(.rond(500, 258, 23, 24))
        for i in 0..<6 {
            let y: CGFloat = 430 + CGFloat(i) * 26
            t += Trace.fins(.arrondi((481, y), (490, y + 9), (510, y + 9), (519, y)))
        }
        return t + symetrie(Trace.fins(.trait((508, 290), (515, 335)), .trait((515, 300), (521, 345)))) + Trace.traits(.rond(488, 254, 6, 7), .rond(512, 254, 6, 7))
    }()

    static let moulin: [Trace] = {
        var t = Trace.traits(.souple((20, 610), (250, 585), (500, 600), (750, 580), (980, 605)))
        let tour = ligne([(405, 280), (575, 280), (620, 660), (360, 660), (405, 280)])
        t += Trace.pleine(tour)
        for rang in 0..<14 {
            let y: CGFloat = 305 + CGFloat(rang) * 25
            let demi: CGFloat = 85 + (y - 280) * 0.118
            for i in 0..<4 where (i * 5 + rang * 3) % 7 < 3 {
                let x: CGFloat = 490 - demi + 14 + CGFloat(i) * demi * 0.48 + (rang % 2 == 0 ? 0 : 16)
                if x + 34 < 490 + demi { t += Trace.fins(.rectangle(x, y, 32, 13)) }
            }
        }
        t += Trace.hachurer(ligne([(545, 280), (575, 280), (620, 660), (570, 660)]), angle: 2.3, pas: 11)
        t += Trace.pleine(.souple(ferme: true, (380, 282), (400, 215), (490, 155), (580, 215), (600, 282), (490, 292)))
        t += Trace.fins(.souple((490, 158), (445, 210), (432, 286)), .souple((490, 158), (535, 210), (548, 286)))
        let porte = Forme.ligne([CGPoint(x: 455, y: 660), CGPoint(x: 455, y: 590)] + arc(490, 590, 35, 38, 0.5, 1).points + [CGPoint(x: 525, y: 660)])
        t += Trace.pleine(porte) + Trace.fins(.trait((478, 555), (478, 660)), .trait((502, 555), (502, 660))) + Trace.traits(.rond(515, 618, 4, 4))
        t += Trace.pleine(.rectangle(466, 420, 48, 58)) + Trace.traits(.trait((490, 420), (490, 478)), .trait((466, 449), (514, 449)))
        // Quatre ailes à angle droit, avec leur treillis.
        for i in 0..<4 {
            let a: CGFloat = 0.42 + CGFloat(i) * CGFloat.pi / 2
            let c: CGFloat = cos(a), s: CGFloat = sin(a)
            func p(_ long: CGFloat, _ large: CGFloat) -> Couple { (490 + long * c - large * s, 238 + long * s + large * c) }
            t += Trace.pleine(ligne([p(55, 0), p(215, 0), p(215, 48), p(55, 48), p(55, 0)]))
            for k in 1..<8 {
                let l: CGFloat = 55 + CGFloat(k) * 20
                t += Trace.fins(ligne([p(l, 0), p(l, 48)]))
            }
            t += Trace.fins(ligne([p(55, 16), p(215, 16)]), ligne([p(55, 32), p(215, 32)]))
            t += Trace.pleine(ligne([p(0, -5), p(222, -4), p(222, 4), p(0, 5), p(0, -5)]))
        }
        t += Trace.pleine(.rond(490, 238, 15, 15))
        // Tulipes : elles rapetissent avec la distance.
        for (rang, y, h) in [(0, CGFloat(640), CGFloat(20)), (1, CGFloat(700), CGFloat(34))] {
            for i in 0..<(rang == 0 ? 13 : 11) {
                let x: CGFloat = 60 + CGFloat(i) * (rang == 0 ? 73 : 88)
                if rang == 0 && x > 335 && x < 645 { continue }
                t += Trace.fins(.souple((x, y - h * 0.4), (x + 2, y), (x, y + h)))
                t += Trace.pleine(.souple(ferme: true, (x - h * 0.35, y - h * 1.3), (x - h * 0.12, y - h * 0.95), (x, y - h * 1.4), (x + h * 0.12, y - h * 0.95), (x + h * 0.35, y - h * 1.3), (x + h * 0.32, y - h * 0.5), (x, y - h * 0.3), (x - h * 0.32, y - h * 0.5)))
            }
        }
        return t + Trace.traits(.souple((90, 180), (110, 150), (145, 152), (170, 125), (215, 135), (228, 165), (262, 180), (90, 180)))
    }()
}
