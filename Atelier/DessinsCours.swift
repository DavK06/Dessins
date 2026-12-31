import Foundation

/// Dessins des cours ajoutés en version 1.0.
enum DessinsCours {
    typealias P = (CGFloat, CGFloat)

    static func deplacer(_ t: [Trace], _ k: CGFloat, _ dx: CGFloat, _ dy: CGFloat) -> [Trace] {
        t.map { u in
            Trace(forme: .ligne(u.forme.points.map { CGPoint(x: $0.x * k + dx, y: $0.y * k + dy) }), encre: u.encre)
        }
    }
    static func encre(_ t: [Trace], _ e: Encre) -> [Trace] {
        t.filter { !$0.encre.estSurface }.map { Trace(forme: $0.forme, encre: e) }
    }
    static func tube(_ a: P, _ m: P, _ b: P, _ r: [CGFloat]) -> Tube { Tube(.souple(a, m, b), rayons: r) }

    // MARK: Les rayures

    static func balle(_ genre: Int, _ x: CGFloat, _ y: CGFloat, _ r: CGFloat) -> [Trace] {
        var t: [Trace] = Trace.traits(.rond(x, y, r, r))
        for i in -2...2 {
            let k: CGFloat = CGFloat(i) * 0.33
            if genre == 0 {
                let h: CGFloat = r * (1 - k * k).squareRoot()
                t += Trace.traits(.trait((x + k * r, y - h), (x + k * r, y + h)))
            } else {
                // Méridiens : tous partent du haut et se rejoignent en bas.
                let l: CGFloat = r * sin(k * 1.65)
                t += Trace.traits(l >= 0 ? Galerie.arc(x, y, l, r, -0.25, 0.25) : Galerie.arc(x, y, -l, r, 0.25, 0.75))
            }
        }
        return t
    }

    static let serpent: [Trace] = {
        let corps = Tube(.souple((215, 215), (330, 150), (470, 200), (480, 330), (350, 420), (300, 540), (430, 640), (620, 600), (700, 470), (800, 400), (905, 450)), rayons: [40, 50, 56, 58, 58, 58, 56, 50, 38, 24, 5])
        var t = Trace.pleine(corps.contour)
        for i in stride(from: 12, to: corps.axe.count - 8, by: 6) {
            let a = corps.gauche[i], b = corps.droite[i], c = corps.axe[min(corps.axe.count - 1, i + 1)], o = corps.axe[i]
            let n: CGFloat = max(1, hypot(c.x - o.x, c.y - o.y)), large: CGFloat = hypot(a.x - b.x, a.y - b.y) * 0.22
            let dx: CGFloat = (c.x - o.x) / n * large, dy: CGFloat = (c.y - o.y) / n * large
            t += Trace.traits(.courbe(a, CGPoint(x: a.x + dx * 1.3, y: a.y + dy * 1.3), CGPoint(x: b.x + dx * 1.3, y: b.y + dy * 1.3), b))
        }
        t += Trace.traits(.souple((135, 262), (95, 280), (70, 268)), .trait((95, 280), (78, 302)))
        t += Trace.pleine(.souple(ferme: true, (255, 165), (185, 170), (130, 220), (125, 270), (175, 285), (245, 260)))
        return t + Trace.traits(.rond(188, 208, 13, 15), .rond(185, 210, 5, 7), .souple((140, 255), (170, 262), (205, 245)))
    }()

    // MARK: Le caractère d'un personnage

    static let gentil: [Trace] = Trace.pleine(.rond(450, 640, 48, 22)) + Trace.pleine(.rond(550, 640, 48, 22))
        + Trace.pleine(.souple(ferme: true, (315, 420), (250, 440), (235, 490), (290, 490))) + Trace.pleine(.souple(ferme: true, (685, 420), (750, 440), (765, 490), (710, 490)))
        + Trace.pleine(.rond(500, 420, 205, 215)) + Trace.traits(.rond(435, 370, 20, 26), .rond(565, 370, 20, 26), .arrondi((420, 460), (450, 530), (550, 530), (580, 460)), .rond(375, 440, 24, 15), .rond(625, 440, 24, 15))

    static let costaud: [Trace] = {
        var t = Trace.pleine(.rectangle(375, 560, 95, 120)) + Trace.pleine(.rectangle(530, 560, 95, 120))
        t += Trace.pleine(.rectangle(350, 655, 125, 45)) + Trace.pleine(.rectangle(525, 655, 125, 45))
        t += Trace.pleine(.trait((275, 270), (195, 285), (175, 470), (255, 475), (300, 340), (275, 270))) + Trace.pleine(.trait((725, 270), (805, 285), (825, 470), (745, 475), (700, 340), (725, 270)))
        t += Trace.pleine(.rectangle(160, 465, 110, 95)) + Trace.pleine(.rectangle(730, 465, 110, 95))
        for k in 1...3 { t += Trace.traits(.trait((160 + CGFloat(k) * 27, 530), (160 + CGFloat(k) * 27, 560)), .trait((730 + CGFloat(k) * 27, 530), (730 + CGFloat(k) * 27, 560))) }
        t += Trace.pleine(.trait((265, 255), (735, 255), (690, 580), (310, 580), (265, 255))) + Trace.traits(.trait((317, 525), (683, 525))) + Trace.pleine(.rectangle(462, 512, 76, 62))
        t += Trace.pleine(.rectangle(395, 75, 210, 200)) + Trace.traits(.trait((425, 140), (485, 155)), .trait((575, 140), (515, 155)), .rond(460, 175, 8, 9), .rond(540, 175, 8, 9), .trait((450, 230), (550, 230)), .trait((395, 110), (605, 110)))
        return t
    }()

    static let malin: [Trace] = Trace.pleine(.trait((430, 640), (400, 705), (470, 690), (470, 640))) + Trace.pleine(.trait((570, 640), (600, 705), (530, 690), (530, 640)))
        + Trace.traits(.trait((400, 480), (290, 420), (245, 330)), .trait((245, 330), (215, 315)), .trait((245, 330), (240, 295)), .trait((600, 480), (720, 530), (780, 470)), .trait((780, 470), (812, 465)), .trait((780, 470), (790, 435)))
        + Trace.pleine(.trait((500, 330), (680, 650), (320, 650), (500, 330))) + Trace.pleine(.trait((360, 190), (640, 190), (500, 430), (360, 190)))
        + Trace.pleine(.trait((395, 190), (520, 30), (610, 190), (395, 190))) + Trace.traits(.trait((415, 225), (480, 260), (435, 262), (415, 225)), .trait((585, 225), (520, 260), (565, 262), (585, 225)), .souple((455, 325), (500, 335), (548, 300)))

    // MARK: Deux points de fuite

    static let fuiteG: P = (40, 330), fuiteD: P = (960, 330)
    static func sur(_ a: P, _ b: P, x: CGFloat) -> P { (x, a.1 + (b.1 - a.1) * (x - a.0) / (b.0 - a.0)) }
    static func croiser(_ a: P, _ b: P, _ c: P, _ d: P) -> P {
        let m1: CGFloat = (b.1 - a.1) / (b.0 - a.0), m2: CGFloat = (d.1 - c.1) / (d.0 - c.0)
        let x: CGFloat = (c.1 - a.1 + m1 * a.0 - m2 * c.0) / (m1 - m2)
        return (x, a.1 + m1 * (x - a.0))
    }
    static func boite(reperes: Bool, juste: Bool = true) -> [Trace] {
        let h: P = (470, 430), b: P = (470, 650)
        var hd = sur(h, fuiteD, x: 700), bd = sur(b, fuiteD, x: 700), hg = sur(h, fuiteG, x: 270), bg = sur(b, fuiteG, x: 270)
        var fond = croiser(hd, fuiteG, hg, fuiteD)
        if !juste {
            // Les arêtes s'écartent au lieu de se rapprocher.
            hd = (700, 335); bd = (700, 690); hg = (270, 340); bg = (270, 700); fond = (485, 250)
        }
        var t: [Trace] = []
        if reperes {
            t += Trace.traits(.trait((20, 330), (980, 330)))
            for p in [h, b] { t += Trace.accents(.trait(p, fuiteG), .trait(p, fuiteD)) }
            t += Trace.accents(.trait(hd, fuiteG), .trait(hg, fuiteD), .rond(fuiteG.0, 330, 10, 10), .rond(fuiteD.0, 330, 10, 10))
        }
        return t + Trace.traits(.trait(h, b), .trait(h, hd, bd, b), .trait(h, hg, bg, b), .trait(hd, fond, hg))
    }
    static func maison(reperes: Bool) -> [Trace] {
        let h: P = (430, 230), b: P = (430, 620)
        func d(_ y: CGFloat, _ x: CGFloat) -> P { sur((430, y), fuiteD, x: x) }
        func g(_ y: CGFloat, _ x: CGFloat) -> P { sur((430, y), fuiteG, x: x) }
        let hd = d(230, 750), bd = d(620, 750), hg = g(230, 210), bg = g(620, 210)
        // Milieu du pignon : croisement des diagonales de la façade.
        let milieu = croiser(h, bg, b, hg)
        let baseM = g(230, milieu.0)
        let faite: P = (milieu.0, 75)
        let baseFond = croiser(baseM, fuiteD, hd, fuiteG)
        let faiteFond = sur(faite, fuiteD, x: baseFond.0)
        var t: [Trace] = []
        if reperes {
            t += Trace.traits(.trait((20, 330), (980, 330)))
            t += Trace.accents(.trait(h, fuiteG), .trait(b, fuiteG), .trait(h, fuiteD), .trait(b, fuiteD), .trait(faite, fuiteD), .trait(h, bg), .trait(b, hg), .trait((milieu.0, bg.1), faite), .rond(40, 330, 10, 10), .rond(960, 330, 10, 10))
            return t + Trace.traits(.trait(h, b), .trait(h, hd, bd, b), .trait(h, hg, bg, b), .trait(hg, faite, h), .trait(faite, faiteFond, hd))
        }
        t += Trace.pleine(.trait(h, b, bg, hg, faite, h)) + Trace.pleine(.trait(h, b, bd, hd, h)) + Trace.pleine(.trait(faite, faiteFond, hd, h, faite))
        // Tuiles : elles suivent le même point de fuite.
        for i in 1..<5 {
            let k: CGFloat = CGFloat(i) / 5
            let a: P = (faite.0 + (h.0 - faite.0) * k, faite.1 + (h.1 - faite.1) * k), c: P = (faiteFond.0 + (hd.0 - faiteFond.0) * k, faiteFond.1 + (hd.1 - faiteFond.1) * k)
            t += Trace.fins(.trait(a, c))
        }
        t += Trace.traits(.trait(d(620, 520), d(395, 520), d(395, 590), d(620, 590)))
        for x in [CGFloat(635)] {
            t += Trace.traits(.trait(d(350, x), d(350, x + 75), d(480, x + 75), d(480, x), d(350, x)), .trait(d(415, x), d(415, x + 75)), .trait(d(350, x + 39), d(480, x + 39)))
        }
        t += Trace.traits(.trait(g(330, 285), g(330, 365), g(480, 365), g(480, 285), g(330, 285)), .trait(g(405, 285), g(405, 365)), .trait(g(330, 327), g(480, 327)), .rond(milieu.0, 172, 17, 21))
        t += Trace.hachurer(.trait(h, b, bg, hg, faite, h), angle: 2.2, pas: 17)
        return t + Trace.traits(.trait(bg, (60, bg.1 + 25)), .trait(bd, (940, bd.1 + 25)))
    }

    // MARK: La main

    static let bases: [P] = [(405, 425), (466, 402), (527, 406), (585, 432)]
    static let angles: [CGFloat] = [-1.78, -1.62, -1.48, -1.25]
    static func doigt(_ i: Int, _ l: CGFloat) -> P { (bases[i].0 + l * cos(angles[i]), bases[i].1 + l * sin(angles[i])) }
    static func mainSimple(_ l: [CGFloat], details: Bool = true) -> [Trace] {
        var formes: [Forme] = [.souple(ferme: true, (385, 415), (500, 385), (612, 425), (622, 540), (590, 650), (585, 735), (425, 735), (415, 650), (375, 560))]
        for i in 0..<4 {
            let b = bases[i], a = doigt(i, l[i])
            let corps = Tube(.souple((b.0, b.1 + 35), ((a.0 + b.0) / 2, (a.1 + b.1) / 2), a), rayons: [30, 27, 23])
            formes += [corps.contour, .rond(a.0, a.1, 23, 23)]
        }
        formes += [Tube(.souple((440, 625), (340, 540), (268, 440)), rayons: [62, 38, 25]).contour, .rond(268, 440, 25, 25)]
        var t: [Trace] = formes.map { Trace(forme: $0, encre: .contour) } + formes.map { Trace(forme: $0, encre: .papier) }
        if !details { return t }
        for i in 0..<4 {
            let c: CGFloat = cos(angles[i]), s: CGFloat = sin(angles[i])
            for k in [CGFloat(0.02), 0.45, 0.76] {
                let p = doigt(i, l[i] * k), r: CGFloat = 16
                t += Trace.traits(.arrondi((p.0 + s * r, p.1 - c * r), (p.0 + s * 6 - c * 5, p.1 - c * 6 - s * 5), (p.0 - s * 6 - c * 5, p.1 + c * 6 - s * 5), (p.0 - s * r, p.1 + c * r)))
            }
        }
        return t + Trace.traits(.souple((388, 480), (440, 520), (462, 600), (440, 690)), .souple((610, 480), (550, 500), (480, 480), (450, 445)), .souple((395, 505), (480, 535), (585, 590)), .arrondi((300, 505), (318, 498), (330, 488), (340, 472)))
    }
    static let longueurs: [CGFloat] = [205, 245, 222, 165]
    static let mainReperes: [Trace] = {
        var t = encre(mainSimple(longueurs, details: false), .fantome).filter { _ in true }
        t += Trace.accents(.trait((385, 430), (466, 398), (530, 402), (612, 440), (590, 700), (420, 700), (385, 430)), .trait((420, 620), (268, 430)))
        for i in 0..<4 { t += Trace.accents(.trait(bases[i], doigt(i, longueurs[i] + 22))) }
        let d = (0..<4).map { doigt($0, longueurs[$0] + 22) }, m = (0..<4).map { doigt($0, longueurs[$0] * 0.45) }
        return t + Trace.accents(.souple(d[0], d[1], d[2], d[3]), .souple(m[0], m[1], m[2], m[3]))
    }()
    static let phalanges: [Trace] = {
        // Trois cylindres de plus en plus courts, puis le doigt plié.
        var t: [Trace] = []
        let droit: [(P, P, CGFloat)] = [((250, 690), (250, 440), 62), ((250, 415), (250, 250), 54), ((250, 225), (250, 105), 46)]
        for (a, b, r) in droit {
            t += Trace.pleine(.ligne([CGPoint(x: a.0 - r, y: a.1), CGPoint(x: b.0 - r, y: b.1)] + Galerie.arc(b.0, b.1, r, 15, 0.5, 1).points + Galerie.arc(a.0, a.1, r, 15, 0, 0.5).points))
            t += Trace.traits(Galerie.arc(b.0, b.1, r, 15, 0, 0.5))
        }
        let plie: [(P, P, CGFloat)] = [((560, 690), (610, 440), 60), ((630, 400), (775, 330), 52), ((815, 335), (870, 430), 44)]
        for (a, b, r) in plie { t += Trace.pleine(tube(a, ((a.0 + b.0) / 2, (a.1 + b.1) / 2), b, [r, r, r * 0.95]).contour) }
        return t + Trace.accents(.rond(620, 418, 20, 20), .rond(797, 328, 18, 18), .rond(250, 428, 20, 20), .rond(250, 238, 18, 18))
    }()

    // MARK: Les calques

    static let toucanFormes: [Trace] = Trace.accents(.ovale(560, 420, 115, 185, angle: 0.35), .rond(470, 215, 92, 88), .ovale(270, 235, 165, 55, angle: -0.1), .ovale(690, 625, 42, 112, angle: -0.35), .trait((90, 610), (930, 570)))
    static let toucanTraits: [Trace] = {
        var t = Trace.traits(.souple((400, 160), (450, 122), (530, 130), (580, 190), (620, 270), (680, 370), (700, 480), (670, 570)),
                             .souple((400, 270), (430, 330), (430, 420), (470, 520), (550, 590)),
                             .souple((398, 165), (280, 160), (160, 190), (105, 255), (100, 310), (150, 285), (270, 275), (398, 272)), .souple((400, 222), (270, 222), (150, 245), (104, 285)), .souple((398, 162), (410, 215), (400, 272)))
        t += Trace.traits(.souple((640, 590), (655, 670), (700, 735)), .souple((700, 735), (745, 725), (745, 690), (700, 560)), .trait((680, 610), (722, 730)))
        t += Trace.traits(.souple((560, 290), (510, 390), (540, 510), (640, 590), (680, 520)), .souple((560, 440), (600, 510), (655, 545)), .souple((580, 380), (620, 450), (680, 490)))
        t += Trace.traits(.rond(468, 200, 34, 32), .rond(466, 200, 15, 16), .souple((405, 285), (460, 330), (540, 310), (580, 240)))
        t += Trace.traits(.trait((90, 595), (505, 577)), .trait((640, 578), (930, 555)), .trait((90, 632), (640, 608)), .trait((740, 602), (930, 590)))
        for x in [CGFloat(515), 545, 590, 620] { t += Trace.traits(.souple((x, 575), (x - 8, 600), (x, 625), (x + 12, 600), (x + 10, 575))) }
        return t
    }()
    static let toucanCouleurs: [Trace] = Trace.gris(0.55, .souple(ferme: true, (405, 285), (460, 330), (540, 310), (580, 240), (680, 370), (700, 480), (680, 570), (640, 592), (550, 590), (470, 520), (430, 420), (430, 330)))
        + [Trace(forme: .souple(ferme: true, (398, 165), (280, 160), (160, 190), (105, 255), (100, 310), (150, 285), (270, 275), (398, 272)), encre: .aplatAccent)]
        + Trace.gris(0.2, .trait((90, 595), (930, 555), (930, 590), (90, 632), (90, 595))) + Trace.gris(0.35, .trait((640, 590), (700, 735), (745, 725), (700, 560), (640, 590)))
    static let etapes: [Trace] = {
        let k: CGFloat = 0.32
        var t: [Trace] = []
        for (i, d) in [toucanFormes, toucanFormes.map { Trace(forme: $0.forme, encre: .fantome) } + toucanTraits, toucanCouleurs + toucanTraits].enumerated() {
            t += deplacer(Trace.traits(.rectangle(0, 0, 1000, 750)) + d, k * 0.96, 12 + CGFloat(i) * 330, 230)
        }
        return t
    }()
    static let pile: [Trace] = {
        // Trois feuilles transparentes vues de côté.
        func feuille(_ y: CGFloat, _ d: [Trace]) -> [Trace] {
            func p(_ q: CGPoint) -> CGPoint { CGPoint(x: 90 + q.x * 0.5 + q.y * 0.28, y: y + 190 - q.y * -0.0 + q.y * 0.2 - q.x * 0.1) }
            return (Trace.pleine(.rectangle(0, 0, 1000, 750)) + d).map { Trace(forme: .ligne($0.forme.points.map(p)), encre: $0.encre) }
        }
        return feuille(355, toucanFormes) + feuille(170, toucanCouleurs) + feuille(-15, toucanTraits)
    }()

    // MARK: Tête de trois quarts

    static let craneTourne: [Trace] = Trace.traits(.rond(530, 280, 205, 205)) + Trace.accents(Galerie.arc(530, 280, 120, 205, 0.25, 0.75), Galerie.arc(530, 280, 205, 45, 0, 0.5))
        + Trace.legers(Galerie.arc(530, 280, 120, 205, -0.25, 0.25), Galerie.arc(530, 280, 205, 45, 0.5, 1), .ovale(640, 300, 95, 145, angle: 0))
        + Trace.traits(.souple((345, 370), (358, 470), (385, 560), (430, 605), (500, 590), (610, 520), (668, 430)))
        + Trace.accents(.souple((425, 372), (415, 470), (435, 600)))

    static func trois(juste: Bool) -> [Trace] {
        var t = Trace.traits(.souple((585, 545), (590, 610), (640, 665), (770, 725)), .souple((715, 440), (735, 560), (790, 640), (880, 690)), .souple((590, 615), (520, 680), (470, 730)))
        let visage = Forme.souple(ferme: true, (400, 120), (372, 200), (362, 275), (352, 312), (366, 348), (356, 392), (366, 440), (380, 490), (392, 545), (430, 588), (480, 588), (560, 550), (630, 490), (668, 420), (720, 380), (735, 250), (690, 130), (560, 70))
        t += Trace.pleine(visage)
        t += Trace.pleine(.souple(ferme: true, (672, 345), (690, 308), (722, 312), (730, 355), (712, 405), (688, 428), (674, 400))) + Trace.traits(.souple((690, 340), (708, 330), (712, 360), (694, 385)))
        // Cheveux en masse, avec leur sens.
        t += Trace.pleine(.souple(ferme: true, (385, 185), (375, 120), (440, 55), (570, 28), (710, 70), (785, 190), (780, 330), (740, 440), (728, 360), (715, 305), (675, 310), (655, 340), (640, 250), (590, 185), (490, 150)))
        for i in 0..<9 {
            let k: CGFloat = CGFloat(i) / 9
            t += Trace.fins(.souple((400 + k * 60, 165 - k * 85), (560 + k * 40, 150 - k * 95), (680 + k * 60, 210 - k * 60), (720 + k * 45, 330 - k * 40)))
        }
        func oeil(_ x: CGFloat, _ l: CGFloat) -> [Trace] {
            let y: CGFloat = 325
            var r = Trace.traits(.souple(ferme: true, (x - l, y + 4), (x - l * 0.4, y - 17), (x + l * 0.4, y - 15), (x + l, y + 6), (x + l * 0.3, y + 15), (x - l * 0.5, y + 14)))
            r += Trace.gris(0.4, .rond(x - l * 0.12, y, l * 0.4, 14)) + Trace.traits(.rond(x - l * 0.12, y, l * 0.4, 14)) + Trace.gris(0.95, .rond(x - l * 0.12, y, l * 0.18, 7))
            r += Trace.traits(.souple((x - l * 1.1, y - 38), (x - l * 0.2, y - 56), (x + l * 1.15, y - 40))) + Trace.fins(.souple((x - l * 0.9, y - 14), (x, y - 27), (x + l, y - 8)))
            return r
        }
        t += juste ? oeil(400, 25) + oeil(530, 41) : oeil(432, 41) + oeil(570, 41)
        // Nez et bouche suivent l'axe courbe ; sur la version fausse, ils restent de face.
        if juste {
            t += Trace.traits(.souple((432, 335), (412, 385), (393, 425), (400, 440), (425, 446)), .souple((446, 425), (458, 440), (444, 452), (425, 446)))
            t += Trace.traits(.souple((392, 498), (412, 488), (425, 492), (442, 487), (500, 500)), .souple((400, 503), (425, 524), (460, 520), (490, 503)), .souple((420, 545), (440, 550), (460, 544)))
        } else {
            t += Trace.traits(.souple((478, 425), (472, 440), (500, 450), (528, 440), (522, 425)), .souple((440, 498), (485, 490), (500, 494), (515, 490), (560, 498)), .souple((455, 503), (500, 522), (545, 503)))
        }
        t += Trace.hachurer(.souple(ferme: true, (565, 545), (630, 488), (664, 425), (668, 360), (640, 390), (610, 450), (560, 505)), angle: 2.2, pas: 10)
        return t + Trace.hachurer(.souple(ferme: true, (590, 545), (650, 480), (700, 430), (722, 500), (740, 565), (660, 590), (592, 600)), angle: 0.7, pas: 10)
    }
    static let troisReperes: [Trace] = encre(trois(juste: true).filter { $0.encre != .hachure }, .fantome)
        + Trace.accents(.souple((470, 105), (412, 200), (398, 330), (404, 470), (432, 590)), .souple((352, 322), (440, 338), (560, 338), (690, 315)), .souple((360, 436), (430, 450), (560, 448), (690, 420)), .rond(545, 255, 200, 200))

    // MARK: Les matières

    static func boule(_ genre: Int) -> [Trace] {
        let c = CGPoint(x: 500, y: 340), r: CGFloat = 240
        var t = Trace.gris(genre == 2 ? 0.22 : 0.42, .ovale(610, 590, 280, 42, angle: 0.02)) + Trace.pleine(.rond(c.x, c.y, r, r))
        func bande(_ y0: CGFloat, _ y1: CGFloat, _ v: CGFloat, _ creux: CGFloat) {
            // Bande horizontale courbée par la boule.
            var haut: [CGPoint] = [], bas: [CGPoint] = []
            for i in 0...40 {
                let u: CGFloat = CGFloat(i) / 20 - 1
                func p(_ y: CGFloat) -> CGPoint {
                    let l: CGFloat = r * (1 - y * y).squareRoot()
                    return CGPoint(x: c.x + u * l, y: c.y + y * r + creux * (1 - u * u))
                }
                haut.append(p(y0)); bas.append(p(y1))
            }
            t += Trace.gris(v, .ligne(haut + bas.reversed()))
        }
        switch genre {
        case 4: // Hachures seules, avant l'estompe.
            for (b, a, p) in [(-0.1, 2.3, 13), (0.3, 2.3, 13), (0.45, 0.8, 13)] as [(CGFloat, CGFloat, CGFloat)] { t += Trace.hachurer(.ombreBoule(c, rayon: r - 4, angle: 0.75, bord: b), angle: a, pas: p) }
        case 5: // Les mêmes, fondues.
            for i in 0..<22 { t += Trace.gris(0.045, .ombreBoule(c, rayon: r - 2, angle: 0.75, bord: -0.45 + CGFloat(i) * 0.062)) }
        case 0: // Mat : passage doux.
            for i in 0..<12 { t += Trace.gris(0.062, .ombreBoule(c, rayon: r - 2, angle: 0.75, bord: -0.35 + CGFloat(i) * 0.1)) }
            t += Trace.hachurer(.ombreBoule(c, rayon: r - 4, angle: 0.75, bord: 0.4), angle: 2.3, pas: 11)
        case 1: // Métal : bandes nettes, noir contre blanc.
            bande(-0.86, -0.62, 0.3, -20); bande(0.0, 0.2, 0.92, 18); bande(0.2, 0.44, 0.6, 26); bande(0.44, 0.62, 0.3, 28); bande(0.86, 0.95, 0.5, 14)
            t += [Trace(forme: .ovale(400, 215, 58, 32, angle: -0.6), encre: .papier)] + Trace.fins(.ovale(400, 215, 58, 32, angle: -0.6))
            t += Trace.gris(0.5, .ombreBoule(c, rayon: r - 2, angle: 0.3, bord: 0.86))
        case 2: // Verre : on voit à travers, bords sombres.
            t += Trace.traits(.trait((40, 420), (262, 420)), .trait((738, 420), (960, 420)), .souple((285, 270), (400, 238), (600, 238), (715, 270)))
            t += Trace.gris(0.28, .ombreBoule(c, rayon: r - 2, angle: 0.75, bord: 0.82)) + Trace.gris(0.4, .ombreBoule(c, rayon: r - 2, angle: 0.75, bord: 0.93)) + Trace.gris(0.3, .ombreBoule(c, rayon: r - 2, angle: 3.9, bord: 0.92))
            t += Trace.traits(.souple(ferme: true, (365, 185), (420, 155), (450, 170), (400, 215), (360, 265), (340, 250))) + [Trace(forme: .ovale(620, 588, 95, 17, angle: 0.02), encre: .papier)] + Trace.fins(.ovale(620, 588, 95, 17, angle: 0.02), .souple((640, 500), (680, 450), (700, 385)))
        default: // Bois : veines qui tournent autour de la boule.
            for i in 0..<9 {
                let y: CGFloat = -0.86 + CGFloat(i) * 0.215
                let l: CGFloat = r * (1 - y * y).squareRoot()
                t += Trace.fins(.ligne((0...50).map { (j: Int) -> CGPoint in
                    let u: CGFloat = CGFloat(j) / 25 - 1
                    let noeud: CGFloat = 34 * exp(-(u - 0.15) * (u - 0.15) * 14) * (y > 0.05 ? 1 : -1) * exp(-(y - 0.05) * (y - 0.05) * 9)
                    return CGPoint(x: c.x + u * l, y: c.y + y * r + 26 * (1 - u * u) + noeud + 4 * sin(u * 9 + y * 5))
                }))
            }
            t += Trace.traits(.ovale(535, 378, 30, 15, angle: 0)) + Trace.fins(.ovale(535, 378, 14, 6, angle: 0))
            for i in 0..<7 { t += Trace.gris(0.065, .ombreBoule(c, rayon: r - 2, angle: 0.75, bord: -0.1 + CGFloat(i) * 0.13)) }
        }
        return t + Trace.traits(.rond(c.x, c.y, r, r))
    }
    static let quatreMatieres: [Trace] = (0..<4).flatMap { i in
        deplacer(boule(i).filter { !($0.encre == .trait && $0.forme.points.count == 2) }, 0.4, (i % 2 == 0 ? 60 : 540), (i < 2 ? 10 : 375))
    }
    static let deuxMatieres: [Trace] = Trace.traits(.trait((20, 300), (980, 300))) + deplacer(boule(1), 0.85, -70, 70) + deplacer(boule(0), 0.55, 440, 270)

    // MARK: La pose

    struct Pose { var tete: P, cou: P, eg: P, ed: P, hg: P, hd: P, cg: P, cd: P, mg: P, md: P, gg: P, gd: P, pg: P, pd: P }
    static let raide = Pose(tete: (0, 80), cou: (0, 150), eg: (-72, 182), ed: (72, 182), hg: (-42, 400), hd: (42, 400), cg: (-92, 300), cd: (92, 300), mg: (-98, 410), md: (98, 410), gg: (-45, 545), gd: (45, 545), pg: (-48, 685), pd: (48, 685))
    // Appui sur la jambe gauche de l'image : le bassin y monte, l'épaule y descend.
    static let hanche = Pose(tete: (-22, 80), cou: (-14, 150), eg: (-88, 200), ed: (60, 168), hg: (-20, 382), hd: (62, 412), cg: (-150, 300), cd: (108, 285), mg: (-62, 372), md: (128, 398), gg: (-32, 535), gd: (112, 540), pg: (-22, 688), pd: (120, 672))
    static func silhouette(_ q: Pose, _ x: CGFloat) -> [Trace] {
        func p(_ a: P) -> P { (a.0 + x, a.1) }
        func m(_ a: P, _ b: P, _ r: [CGFloat]) -> [Trace] {
            let a = p(a), b = p(b)
            return Trace.pleine(tube(a, ((a.0 + b.0) / 2, (a.1 + b.1) / 2), b, r).contour)
        }
        func rot(_ c: P, _ r: CGFloat) -> [Trace] { Trace.pleine(.rond(c.0 + x, c.1, r, r)) }
        var t: [Trace] = []
        t += Trace.pleine(.ovale(q.pd.0 + x + 14, q.pd.1 + 14, 34, 13, angle: 0.1)) + m(q.hd, q.gd, [35, 32, 22]) + m(q.gd, q.pd, [21, 25, 12]) + rot(q.gd, 17)
        t += Trace.pleine(.ovale(q.pg.0 + x - 14, q.pg.1 + 14, 34, 13, angle: -0.05)) + m(q.hg, q.gg, [35, 32, 22]) + m(q.gg, q.pg, [21, 25, 12]) + rot(q.gg, 17)
        t += m(q.ed, q.cd, [20, 19, 14]) + m(q.cd, q.md, [14, 15, 9]) + rot(q.cd, 12) + rot((q.md.0, q.md.1 + 14), 15)
        // Bassin et buste : deux blocs qui penchent chacun de leur côté.
        let g = p(q.hg), d = p(q.hd)
        t += Trace.pleine(.souple(ferme: true, (g.0 - 26, g.1 - 52), (d.0 + 26, d.1 - 52), (d.0 + 34, d.1 + 14), ((g.0 + d.0) / 2, (g.1 + d.1) / 2 + 40), (g.0 - 34, g.1 + 14)))
        t += m(q.cou, q.tete, [17, 17, 17])
        let a = p(q.eg), b = p(q.ed)
        t += Trace.pleine(.souple(ferme: true, (a.0 - 6, a.1 - 8), (p(q.cou).0, p(q.cou).1 + 10), (b.0 + 6, b.1 - 8), (b.0 - 8, b.1 + 90), (d.0 + 12, d.1 - 72), (g.0 - 12, g.1 - 72), (a.0 + 10, a.1 + 88)))
        t += m(q.eg, q.cg, [20, 19, 14]) + m(q.cg, q.mg, [14, 15, 9]) + rot(q.cg, 12) + rot((q.mg.0, q.mg.1 + 6), 15)
        t += Trace.pleine(.ovale(q.tete.0 + x, q.tete.1, 38, 50, angle: 0.08))
        return t
    }
    static func axes(_ q: Pose, _ x: CGFloat) -> [Trace] {
        let e: P = (q.ed.0 - q.eg.0, q.ed.1 - q.eg.1), h: P = (q.hd.0 - q.hg.0, q.hd.1 - q.hg.1)
        return Trace.accents(.trait((q.eg.0 + x - e.0 * 0.35, q.eg.1 - e.1 * 0.35), (q.ed.0 + x + e.0 * 0.35, q.ed.1 + e.1 * 0.35)),
                             .trait((q.hg.0 + x - h.0 * 0.9, q.hg.1 - 22 - h.1 * 0.9), (q.hd.0 + x + h.0 * 0.9, q.hd.1 - 22 + h.1 * 0.9)),
                             .souple((q.tete.0 + x, q.tete.1), (q.cou.0 + x, q.cou.1), ((q.eg.0 + q.ed.0) / 2 + x, 280), ((q.hg.0 + q.hd.0) / 2 + x, 390)))
    }

    /// Un fichier de points par cours.
    static let fichiers: [(String, [String])] = [
        ("Rayures", ["rayuresNotion", "balleDroite", "balleRonde", "serpent"]),
        ("Caractere", ["troisCaracteres", "gentil", "costaud", "malin"]),
        ("DeuxFuites", ["boiteReperes", "boiteJuste", "boiteFausse", "maisonReperes", "maisonAngle"]),
        ("Main", ["mainReperes", "phalanges", "mainJuste", "mainFausse"]),
        ("Calques", ["pileCalques", "etapesCalques", "toucanFormes", "toucanCouleurs", "toucanTraits"]),
        ("TroisQuarts", ["craneTourne", "troisReperes", "troisJuste", "troisFaux"]),
        ("Matieres", ["quatreMatieres", "bouleMate", "bouleMetal", "bouleVerre", "deuxMatieres"]),
        ("Pose", ["posesReperes", "poseRaide", "poseHanche"]),
        ("Estompe", ["avantApres", "bouleHachuree", "bouleFondue", "deuxBoules"])
    ]

    /// Retire les points qui n'apportent rien : écart maximal d'un tiers de point.
    static func alleger(_ p: [CGPoint]) -> [CGPoint] {
        guard p.count > 2, let a = p.first, let b = p.last else { return p }
        var pire: CGFloat = 0, rang = 0
        let dx = b.x - a.x, dy = b.y - a.y, n = hypot(dx, dy)
        for i in 1..<(p.count - 1) {
            let e = n < 0.01 ? hypot(p[i].x - a.x, p[i].y - a.y) : abs(dx * (p[i].y - a.y) - dy * (p[i].x - a.x)) / n
            if e > pire { pire = e; rang = i }
        }
        if pire < 0.33 { return [a, b] }
        return alleger(Array(p[...rang])).dropLast() + alleger(Array(p[rang...]))
    }

    static let tous: [(String, [Trace])] = [
        ("rayuresNotion", balle(0, 270, 350, 190) + balle(1, 730, 350, 190)), ("balleDroite", balle(0, 500, 375, 270)), ("balleRonde", balle(1, 500, 375, 270)), ("serpent", serpent),
        ("troisCaracteres", deplacer(gentil, 0.42, -40, 200) + deplacer(costaud, 0.42, 290, 185) + deplacer(malin, 0.42, 620, 185)), ("gentil", gentil), ("costaud", costaud), ("malin", malin),
        ("boiteReperes", boite(reperes: true)), ("boiteJuste", boite(reperes: false)), ("boiteFausse", boite(reperes: false, juste: false)), ("maisonReperes", maison(reperes: true)), ("maisonAngle", maison(reperes: false)),
        ("mainReperes", mainReperes), ("phalanges", phalanges), ("mainJuste", mainSimple(longueurs)), ("mainFausse", mainSimple([190, 190, 190, 190])),
        ("pileCalques", pile), ("etapesCalques", etapes), ("toucanFormes", toucanFormes), ("toucanCouleurs", toucanCouleurs), ("toucanTraits", toucanTraits),
        ("craneTourne", craneTourne), ("troisReperes", troisReperes), ("troisJuste", trois(juste: true)), ("troisFaux", trois(juste: false)),
        ("quatreMatieres", quatreMatieres), ("bouleMate", boule(0)), ("bouleMetal", boule(1)), ("bouleVerre", boule(2)), ("deuxMatieres", deuxMatieres),
        ("posesReperes", silhouette(raide, 270) + axes(raide, 270) + silhouette(hanche, 710) + axes(hanche, 710)), ("poseRaide", silhouette(raide, 500)), ("poseHanche", silhouette(hanche, 500)),
        ("avantApres", deplacer(boule(4), 0.66, -90, 110) + deplacer(boule(5), 0.66, 380, 110)), ("bouleHachuree", boule(4)), ("bouleFondue", boule(5)), ("deuxBoules", deplacer(boule(5), 0.85, -60, 60) + deplacer(boule(5), 0.5, 470, 290))
    ]
}
