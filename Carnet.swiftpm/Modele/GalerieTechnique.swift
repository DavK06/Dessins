import Foundation

private typealias Couple = (CGFloat, CGFloat)

private func ligne(_ c: [Couple]) -> Forme { .ligne(c.map { CGPoint(x: $0.0, y: $0.1) }) }

/// Traces et leurs reflets par rapport à l'axe vertical de la page.
private func symetrie(_ t: [Trace]) -> [Trace] {
    t + t.map { Trace(forme: $0.forme.miroir, encre: $0.encre) }
}

/// Contour fermé symétrique, à partir de sa moitié droite, de haut en bas.
private func symetrique(_ moitie: [Forme]) -> Forme {
    let droite = moitie.flatMap(\.points)
    let gauche = droite.reversed().map { CGPoint(x: 1000 - $0.x, y: $0.y) }
    return .ligne(droite + gauche + [droite[0]])
}

/// Modèles pour les 9-12 ans, les ados et les adultes.
extension Galerie {
    // MARK: 9-12 ans

    static let montgolfiere: [Trace] = {
        /// Demi-largeur du ballon à la hauteur `v`, de 0 (sommet) à 1 (bas).
        func largeur(_ v: CGFloat) -> CGFloat {
            if v < 0.42 {
                let u: CGFloat = (0.42 - v) / 0.42
                return 215 * (1 - u * u).squareRoot()
            }
            let u: CGFloat = (v - 0.42) / 0.58
            return 215 - 160 * u * u * (1.6 - 0.6 * u)
        }
        func bord(_ x: CGFloat, _ y: CGFloat, _ e: CGFloat, _ part: CGFloat) -> [CGPoint] {
            (0...50).map { (i: Int) -> CGPoint in
                let v: CGFloat = CGFloat(i) / 50
                return CGPoint(x: x + largeur(v) * part * e, y: y + v * 480 * e)
            }
        }
        func ballon(_ x: CGFloat, _ y: CGFloat, _ e: CGFloat) -> [Trace] {
            let droite = bord(x, y, e, 1), gauche = bord(x, y, e, -1)
            var t = Trace.pleine(.ligne(droite + gauche.reversed()))
            let parts: [CGFloat] = [-0.8, -0.32, 0.32, 0.8]
            for p in parts { t += Trace.traits(.ligne(bord(x, y, e, p))) }
            // Les bandes sont courbes : elles entourent le ballon.
            for i in [16, 26] {
                let a = gauche[i], b = droite[i]
                let creux: CGFloat = a.y + 46 * e
                t += Trace.traits(.arrondi((a.x, a.y), (a.x + 50 * e, creux), (b.x - 50 * e, creux), (b.x, b.y)))
            }
            let bas: CGFloat = y + 480 * e
            t += Trace.traits(.arrondi((x - 55 * e, bas), (x - 30 * e, bas + 16 * e), (x + 30 * e, bas + 16 * e), (x + 55 * e, bas)))
            for k in [CGFloat(-48), -20, 20, 48] {
                t += Trace.fins(.trait((x + k * e, bas + 6 * e), (x + k * 0.8 * e, bas + 78 * e)))
            }
            t += Trace.pleine(.trait((x - 42 * e, bas + 78 * e), (x + 42 * e, bas + 78 * e), (x + 34 * e, bas + 140 * e), (x - 34 * e, bas + 140 * e), (x - 42 * e, bas + 78 * e)))
            return t
        }
        var t = ballon(840, 90, 0.38) + ballon(470, 40, 1)
        let sombre = Forme.ligne(bord(470, 40, 1, 1) + bord(470, 40, 1, 0.8).reversed())
        t += Trace.hachurer(sombre, angle: 2.2, pas: 10)
        for i in 0..<4 {
            let y: CGFloat = 611 + CGFloat(i) * 13
            t += Trace.fins(.trait((431, y), (509, y)))
        }
        for i in 0..<6 {
            let x: CGFloat = 440 + CGFloat(i) * 12
            t += Trace.fins(.trait((x, 600), (x, 656)))
        }
        t += Trace.traits(.souple((60, 250), (75, 215), (110, 215), (130, 185), (175, 190), (190, 222), (225, 225), (235, 250), (60, 250)))
        return t + Trace.traits(.souple((700, 560), (720, 525), (760, 528), (790, 500), (840, 510), (855, 540), (900, 545), (910, 565), (700, 560)),
                                .souple((30, 715), (170, 670), (320, 700), (480, 725), (680, 690), (850, 675), (970, 705)))
    }()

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

    static let mannequin: [Trace] = {
        /// Pièce de bois entre deux articulations.
        func piece(_ a: Couple, _ b: Couple, _ r: [CGFloat]) -> [Trace] {
            let dx: CGFloat = b.0 - a.0, dy: CGFloat = b.1 - a.1
            let c: Couple = (a.0 + dx * 0.13, a.1 + dy * 0.13), d: Couple = (a.0 + dx * 0.87, a.1 + dy * 0.87)
            let m: Couple = ((a.0 + b.0) / 2, (a.1 + b.1) / 2)
            let tube = Tube(.souple(c, m, d), rayons: r)
            return Trace.pleine(tube.contour) + Trace.fins(.ligne(Array(tube.axe[4...10]).map { CGPoint(x: $0.x + r[1] * 0.35, y: $0.y) }))
        }
        func boule(_ c: Couple, _ r: CGFloat) -> [Trace] {
            Trace.pleine(.rond(c.0, c.1, r, r)) + Trace.fins(.arrondi((c.0 + r * 0.2, c.1 + r * 0.7), (c.0 + r * 0.6, c.1 + r * 0.5), (c.0 + r * 0.7, c.1 + r * 0.2), (c.0 + r * 0.7, c.1 - r * 0.1)))
        }
        // Socle et tige, puis jambe arrière, jambe avant, tronc, bras.
        var t = Trace.pleine(.trait((495, 450), (505, 450), (505, 690), (495, 690), (495, 450)))
        t += Trace.pleine(.ligne(arc(500, 700, 210, 26, 0, 0.5).points + [CGPoint(x: 290, y: 676)] + arc(500, 676, 210, 26, 0.5, 1).points + [CGPoint(x: 710, y: 700)])) + Trace.traits(arc(500, 676, 210, 26, 0, 0.5))
        let r1: Couple = (470, 425), r2: Couple = (420, 535), r3: Couple = (335, 615)
        t += piece(r1, r2, [27, 30, 19]) + piece(r2, r3, [19, 22, 12]) + Trace.pleine(.ovale(320, 645, 34, 13, angle: 1.1)) + boule(r2, 16) + boule(r3, 11)
        let l1: Couple = (530, 425), l2: Couple = (625, 510), l3: Couple = (600, 645)
        t += piece(l1, l2, [27, 30, 19]) + piece(l2, l3, [19, 22, 12]) + Trace.pleine(.ovale(622, 672, 42, 14, angle: 0.1)) + boule(l2, 16) + boule(l3, 11)
        let e1: Couple = (425, 205), e2: Couple = (330, 270), e3: Couple = (300, 160)
        t += piece(e1, e2, [18, 20, 14]) + piece(e2, e3, [14, 16, 9]) + Trace.pleine(.ovale(292, 124, 13, 28, angle: -0.15)) + boule(e2, 12) + boule(e3, 8)
        t += Trace.pleine(.souple(ferme: true, (500, 372), (555, 378), (572, 415), (540, 450), (500, 460), (460, 450), (428, 415), (445, 378)))
        t += boule((500, 348), 30)
        t += Trace.pleine(.souple(ferme: true, (500, 168), (560, 175), (592, 205), (580, 270), (545, 325), (500, 335), (455, 325), (420, 270), (408, 205), (440, 175)))
        t += Trace.fins(.souple((500, 185), (504, 250), (500, 320)), .souple((452, 262), (500, 280), (548, 262)))
        let f1: Couple = (580, 205), f2: Couple = (680, 255), f3: Couple = (760, 175)
        t += piece(f1, f2, [18, 20, 14]) + piece(f2, f3, [14, 16, 9]) + Trace.pleine(.ovale(782, 148, 28, 13, angle: -0.75)) + boule(f2, 12) + boule(f3, 8) + boule(e1, 20) + boule(f1, 20)
        t += Trace.pleine(.trait((488, 140), (512, 140), (512, 170), (488, 170), (488, 140)))
        t += Trace.pleine(.ovale(506, 88, 46, 62, angle: 0.12))
        return t + Trace.fins(.souple((512, 28), (524, 85), (497, 148)), .souple((462, 86), (510, 102), (551, 92)))
    }()

    static let solides: [Trace] = {
        var t = Trace.traits(.trait((30, 300), (970, 300)))
        let ombres: [Forme] = [ligne([(215, 670), (345, 600), (490, 632), (365, 705)]), .souple(ferme: true, (440, 365), (590, 372), (640, 395), (560, 415), (450, 412)), .ovale(880, 640, 105, 24, angle: 0.05), ligne([(815, 430), (960, 455), (830, 462)])]
        for o in ombres { t += Trace.gris(0.38, o) }
        // Cône
        let cone = Forme.ligne([CGPoint(x: 725, y: 110)] + arc(725, 430, 110, 30, 0, 0.5).points + [CGPoint(x: 725, y: 110)])
        let coneSombre = Forme.ligne([CGPoint(x: 725, y: 110)] + arc(725, 430, 110, 30, 0, 0.2).points)
        t += Trace.pleine(cone) + Trace.hachurer(coneSombre, angle: 1.25, pas: 9)
        t += Trace.hachurer(.ligne([CGPoint(x: 725, y: 110)] + arc(725, 430, 110, 30, 0, 0.1).points), angle: 2.3, pas: 11) + Trace.traits(cone)
        // Cylindre
        let corps = Forme.ligne([CGPoint(x: 480, y: 150)] + arc(390, 385, 90, 26, 0, 0.5).points + [CGPoint(x: 300, y: 150), CGPoint(x: 480, y: 150)])
        t += Trace.pleine(corps)
        t += Trace.hachurer(.ligne([CGPoint(x: 480, y: 160)] + arc(390, 385, 90, 26, 0, 0.21).points + [CGPoint(x: 410, y: 176)]), angle: 1.57, pas: 9)
        t += Trace.hachurer(.ligne([CGPoint(x: 480, y: 160)] + arc(390, 385, 90, 26, 0, 0.12).points + [CGPoint(x: 455, y: 170)]), angle: 0.6, pas: 11)
        t += Trace.pleine(.rond(390, 150, 90, 26))
        // Cube : trois faces, trois valeurs.
        let dessus = ligne([(90, 455), (230, 415), (355, 445), (215, 495), (90, 455)])
        let gauche = ligne([(90, 455), (215, 495), (215, 670), (100, 615), (90, 455)])
        let droite = ligne([(215, 495), (355, 445), (345, 600), (215, 670), (215, 495)])
        t += Trace.pleine(dessus) + Trace.pleine(gauche) + Trace.pleine(droite)
        t += Trace.hachurer(gauche, angle: 1.5, pas: 15) + Trace.hachurer(droite, angle: 1.5, pas: 8) + Trace.hachurer(droite, angle: 0.4, pas: 11)
        // Boule : dégradé, puis reflet au bord de l'ombre.
        let c = CGPoint(x: 780, y: 545)
        t += Trace.pleine(.rond(c.x, c.y, 100, 100))
        for i in 0..<9 { t += Trace.gris(0.075, .ombreBoule(c, rayon: 99, angle: 0.75, bord: -0.25 + CGFloat(i) * 0.11)) }
        t += Trace.hachurer(.ombreBoule(c, rayon: 97, angle: 0.75, bord: 0.35), angle: 2.3, pas: 9)
        return t + Trace.traits(.rond(c.x, c.y, 100, 100))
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

    // MARK: Ados et adultes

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
            t += Trace.fins(.trait((rose.x + 8 * cos(a), rose.y + 8 * sin(a)), (rose.x + 22 * cos(a), rose.y + 22 * sin(a))))
        }
        for x in [CGFloat(-190), 0, 190] {
            let q = p(x, 0, f)
            t += Trace.traits(.trait((q.x - 9, y0 + 30), (q.x - 9, y0 - 2), (q.x, y0 - 18), (q.x + 9, y0 - 2), (q.x + 9, y0 + 30), (q.x - 9, y0 + 30)))
        }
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
            t += Trace.fins(.trait((480 + d * cos(a), 375 + d * sin(a)), (480 + 318 * cos(a), 375 + 318 * sin(a))))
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
                if contient(corps, CGPoint(x: x - 22, y: y + 50)) && contient(corps, CGPoint(x: x + 22, y: y + 50)) { t += plume(x, y, 23, 62, 0) }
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
            oeil += Trace.fins(.trait((572 + 47 * cos(a), 215 + 47 * sin(a)), (572 + l * cos(a), 215 + l * sin(a))))
        }
        oeil += Trace.pleine(.rond(572, 215, 43, 43)) + Trace.traits(.rond(572, 215, 36, 36))
        for i in 0..<24 {
            let a: CGFloat = CGFloat(i) / 24 * 2 * CGFloat.pi
            oeil += Trace.fins(.trait((572 + 23 * cos(a), 215 + 23 * sin(a)), (572 + 33 * cos(a), 215 + 33 * sin(a))))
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

    static let portraitOmbre: [Trace] = {
        var t: [Trace] = []
        // Cheveux derrière le visage, puis cou et épaules.
        t += Trace.pleine(.souple(ferme: true, (500, 45), (610, 60), (695, 140), (715, 270), (705, 420), (730, 560), (660, 610), (500, 600), (340, 610), (270, 560), (295, 420), (285, 270), (305, 140), (390, 60)))
        t += Trace.pleine(.ligne(Forme.souple((430, 520), (430, 600), (405, 640), (300, 675), (220, 735)).points + Forme.souple((780, 735), (700, 675), (595, 640), (570, 600), (570, 520)).points))
        t += Trace.traits(.souple((345, 662), (420, 690), (480, 712)), .souple((655, 662), (580, 690), (520, 712)))
        let visage = Forme.souple(ferme: true, (500, 105), (610, 140), (655, 250), (645, 380), (615, 470), (560, 545), (500, 570), (440, 545), (385, 470), (355, 380), (345, 250), (390, 140))
        let ombreCou = Forme.souple(ferme: true, (438, 545), (500, 572), (562, 545), (570, 600), (560, 625), (500, 612), (440, 580))
        t += Trace.hachurer(ombreCou, angle: 0.6, pas: 8) + Trace.hachurer(ombreCou, angle: 2.2, pas: 11) + Trace.pleine(visage)
        // Lumière venant de gauche : le côté droit est modelé par des hachures.
        t += Trace.hachurer(.souple(ferme: true, (648, 250), (644, 380), (614, 470), (560, 543), (510, 566), (560, 505), (592, 430), (604, 340), (625, 280)), angle: 2.3, pas: 9)
        t += Trace.hachurer(.souple(ferme: true, (646, 300), (642, 380), (613, 468), (575, 525), (605, 440), (622, 360)), angle: 0.7, pas: 11)
        t += Trace.hachurer(.souple(ferme: true, (505, 330), (520, 345), (536, 415), (512, 420), (508, 380)), angle: 2.3, pas: 7)
        var oeil: [Trace] = []
        let amande = Forme.souple(ferme: true, (545, 332), (562, 312), (590, 306), (615, 318), (628, 334), (600, 346), (568, 346))
        oeil += Trace.traits(amande) + Trace.gris(0.35, .rond(586, 326, 17, 18)) + Trace.traits(.rond(586, 326, 17, 18)) + Trace.gris(0.95, .rond(586, 326, 8, 9))
        oeil += Trace.fins(.souple((543, 318), (565, 298), (592, 292), (622, 304)), .souple((560, 356), (590, 362), (618, 350)))
        for i in 0..<9 {
            let k: CGFloat = CGFloat(i)
            oeil += Trace.fins(.arrondi((562 + k * 7, 311 - 5 * sin(k * 0.4)), (562 + k * 8, 303), (563 + k * 9, 299), (564 + k * 10, 297)))
        }
        for i in 0..<16 {
            let k: CGFloat = CGFloat(i)
            let y: CGFloat = 280 - 17 * sin(k / 15 * 2.4)
            oeil += Trace.fins(.trait((538 + k * 6.3, y + 7), (546 + k * 6.5, y - 5)), .trait((541 + k * 6.3, y + 5), (551 + k * 6.4, y - 4)))
        }
        t += symetrie(oeil)
        t += [Trace(forme: .rond(580, 319, 4, 4), encre: .papier), Trace(forme: .rond(408, 319, 4, 4), encre: .papier)]
        // Nez
        t += Trace.traits(.souple((462, 415), (455, 428), (466, 436), (480, 432)), .souple((538, 415), (545, 428), (534, 436), (520, 432)), .souple((480, 432), (500, 442), (520, 432)))
        t += Trace.hachurer(.souple(ferme: true, (470, 440), (500, 446), (532, 440), (515, 456), (485, 456)), angle: 0.4, pas: 6)
        // Bouche : la lèvre du haut est plus sombre.
        let levreHaut = Forme.souple(ferme: true, (445, 492), (478, 480), (500, 485), (522, 480), (555, 492), (522, 497), (500, 499), (478, 497))
        let levreBas = Forme.souple(ferme: true, (447, 493), (478, 498), (500, 500), (522, 498), (553, 493), (528, 516), (500, 521), (472, 516))
        t += Trace.gris(0.3, levreHaut) + Trace.hachurer(levreHaut, angle: 1.5, pas: 6) + Trace.gris(0.12, levreBas) + Trace.fins(levreHaut, levreBas) + Trace.traits(.souple((443, 492), (478, 498), (500, 500), (522, 498), (557, 492)))
        t += Trace.fins(.souple((475, 532), (500, 537), (525, 532)))
        // Mèches de devant, puis reflets dans le sens des cheveux.
        let droite = Forme.souple(ferme: true, (455, 72), (560, 70), (665, 140), (690, 280), (690, 440), (715, 575), (665, 520), (648, 400), (640, 260), (590, 170), (500, 130))
        let gauche = Forme.souple(ferme: true, (460, 70), (380, 90), (315, 160), (302, 300), (310, 440), (285, 575), (335, 520), (352, 400), (358, 270), (395, 185), (470, 128))
        t += Trace.pleine(droite) + Trace.pleine(gauche)
        for i in 0..<9 {
            let k: CGFloat = CGFloat(i) / 9
            t += Trace.fins(.souple((465 + k * 25, 78 + (1 - k) * 34), (575 + k * 20, 135 - k * 50), (640 + k * 38, 235 - k * 40), (650 + k * 34, 400), (668 + k * 32, 510 + k * 25)))
            t += Trace.fins(.souple((455 - k * 5, 122 - k * 42), (390 - k * 25, 165 - k * 50), (352 - k * 32, 275 - k * 40), (347 - k * 32, 400), (330 - k * 30, 510 + k * 25)))
        }
        for i in 0..<6 {
            let k: CGFloat = CGFloat(i) * 8
            t += Trace.fins(.trait((655 + k, 430), (672 + k, 540)), .trait((342 - k, 440), (326 - k, 540)))
        }
        return t
    }()
}
