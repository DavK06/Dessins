import Foundation

/// Volumes et articulations (9-12 ans).
extension Galerie {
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
}
