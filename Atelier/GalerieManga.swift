import Foundation

/// Modèles manga : personnages originaux.
enum Manga {
    typealias P = (CGFloat, CGFloat)

    /// Mèches : suite de creux et de pointes, chaque bord légèrement bombé.
    static func meches(_ c: [P], _ bombe: CGFloat = 0.12) -> [CGPoint] {
        var s: [CGPoint] = []
        for i in 0..<(c.count - 1) {
            let a = c[i], b = c[i + 1]
            let k: CGFloat = i % 2 == 0 ? bombe : -bombe * 0.4
            let m = CGPoint(x: (a.0 + b.0) / 2 + (b.1 - a.1) * k, y: (a.1 + b.1) / 2 - (b.0 - a.0) * k)
            for j in 0..<8 {
                let t: CGFloat = CGFloat(j) / 8, u: CGFloat = 1 - t
                s.append(CGPoint(x: u * u * a.0 + 2 * u * t * m.x + t * t * b.0, y: u * u * a.1 + 2 * u * t * m.y + t * t * b.1))
            }
        }
        let f = c[c.count - 1]
        return s + [CGPoint(x: f.0, y: f.1)]
    }

    /// Œil : `s` vaut 1 quand le coin extérieur est à droite.
    static func oeil(_ x: CGFloat, _ y: CGFloat, _ l: CGFloat, _ h: CGFloat, _ s: CGFloat, dur: Bool = false, iris: CGFloat = 0.55) -> [Trace] {
        func p(_ u: CGFloat, _ v: CGFloat) -> P { (x + s * u * l, y + v * h) }
        let blanc = Forme.souple(ferme: true, p(-0.95, -0.1), p(-0.5, -0.75), p(0.2, -0.9), p(0.85, -0.45), p(0.8, 0.45), p(0.3, 0.95), p(-0.5, 0.9))
        var t = [Trace(forme: blanc, encre: .papier)]
        let ix: CGFloat = x + s * 0.02 * l, r: CGFloat = l * iris, ry: CGFloat = h * 0.86
        t += Trace.gris(0.3, .rond(ix, y, r, ry)) + Trace.traits(.rond(ix, y, r, ry))
        t += Trace.gris(0.5, .ligne(Galerie.arc(ix, y, r, ry, 0.5, 1).points)) + Trace.gris(0.95, .rond(ix, y + h * 0.05, r * 0.45, ry * 0.5))
        t += [Trace(forme: .rond(ix - l * 0.2, y - h * 0.38, l * 0.18, h * 0.24), encre: .papier), Trace(forme: .rond(ix + l * 0.2, y + h * 0.42, l * 0.09, h * 0.13), encre: .papier)]
        let bas: CGFloat = dur ? -0.25 : 0
        let cil = Forme.ligne(Forme.souple(p(-1.0, dur ? 0.15 : -0.1), p(-0.5, -0.78 - bas * 0.6), p(0.2, -1.0), p(0.8, -0.68 + bas), p(1.22, -0.5 + bas)).points
            + Forme.souple(p(1.22, -0.5 + bas), p(0.95, -0.2), p(0.75, -0.42), p(0.2, -0.74), p(-0.5, -0.58 - bas * 0.6), p(-1.0, dur ? 0.15 : -0.1)).points)
        t += Trace.gris(0.95, cil) + Trace.traits(.souple(p(-0.35, 0.98), p(0.2, 1.02), p(0.7, 0.72)))
        return t + Trace.fins(.souple(p(-0.6, -1.12), p(0.1, -1.3), p(0.85, -1.0)))
    }
    static func sourcil(_ a: P, _ m: P, _ b: P, _ e: CGFloat) -> [Trace] {
        Trace.gris(0.9, .ligne(Forme.souple(a, m, b).points + Forme.souple(b, (m.0, m.1 + e), (a.0, a.1 + e)).points))
    }

    // MARK: 3-5 ans

    static let chaton: [Trace] = {
        var t = Trace.pleine(Tube(.souple((610, 660), (740, 660), (780, 570), (730, 500)), rayons: [24, 24, 22, 18]).contour)
        t += Trace.pleine(.souple(ferme: true, (500, 440), (600, 500), (640, 640), (590, 705), (410, 705), (360, 640), (400, 500)))
        t += Trace.pleine(.rond(440, 700, 48, 28)) + Trace.pleine(.rond(560, 700, 48, 28))
        t += Trace.pleine(.souple(ferme: true, (290, 230), (275, 60), (330, 50), (460, 130))) + Trace.pleine(.souple(ferme: true, (710, 230), (725, 60), (670, 50), (540, 130)))
        t += Trace.pleine(.rond(500, 300, 250, 195))
        for s in [CGFloat(-1), 1] {
            let x: CGFloat = 500 + s * 115
            t += Trace.gris(0.95, .rond(x, 310, 40, 50)) + [Trace(forme: .rond(x - 12, 288, 15, 18), encre: .papier), Trace(forme: .rond(x + 14, 330, 8, 9), encre: .papier), Trace(forme: .rond(500 + s * 180, 385, 34, 20), encre: .aplatAccent)]
            t += Trace.traits(.trait((500 + s * 215, 330), (500 + s * 300, 315)), .trait((500 + s * 212, 365), (500 + s * 300, 372)))
        }
        return t + Trace.traits(.souple((455, 385), (478, 402), (500, 380), (522, 402), (545, 385)), .souple(ferme: true, (488, 365), (512, 365), (500, 378)))
    }()

    static let onigiri: [Trace] = {
        var t = Trace.traits(.souple((270, 480), (200, 450), (180, 380)), .souple((730, 480), (800, 450), (820, 380)))
        t += Trace.pleine(.rond(410, 670, 50, 30)) + Trace.pleine(.rond(590, 670, 50, 30))
        t += Trace.pleine(.souple(ferme: true, (500, 80), (590, 130), (720, 400), (755, 560), (680, 650), (500, 662), (320, 650), (245, 560), (280, 400), (410, 130)))
        t += Trace.gris(0.75, .trait((390, 500), (610, 500), (610, 658), (390, 658), (390, 500))) + Trace.traits(.trait((390, 658), (390, 500), (610, 500), (610, 658)))
        for s in [CGFloat(-1), 1] {
            t += Trace.gris(0.95, .rond(500 + s * 90, 350, 26, 34)) + [Trace(forme: .rond(492 + s * 90, 336, 9, 12), encre: .papier), Trace(forme: .rond(500 + s * 145, 410, 30, 18), encre: .aplatAccent)]
        }
        return t + Trace.pleine(.souple(ferme: true, (460, 395), (540, 395), (530, 440), (500, 455), (470, 440)))
    }()

    // MARK: 6-8 ans

    static let chibi: [Trace] = {
        var t: [Trace] = []
        // Deux chignons, puis les cheveux de derrière.
        for s in [CGFloat(-1), 1] { t += Trace.pleine(.rond(500 + s * 165, 95, 72, 68)) + Trace.traits(.souple((500 + s * 125, 95), (500 + s * 165, 60), (500 + s * 200, 100), (500 + s * 165, 125))) }
        t += Trace.pleine(.souple(ferme: true, (500, 65), (680, 120), (735, 280), (700, 440), (500, 470), (300, 440), (265, 280), (320, 120)))
        // Jambes, robe et bras.
        for s in [CGFloat(-1), 1] {
            t += Trace.pleine(.trait((500 + s * 25, 610), (500 + s * 70, 610), (500 + s * 65, 690), (500 + s * 28, 690), (500 + s * 25, 610))) + Trace.pleine(.souple(ferme: true, (500 + s * 20, 685), (500 + s * 72, 680), (500 + s * 98, 715), (500 + s * 22, 722)))
            t += Trace.pleine(Tube(.souple((500 + s * 60, 490), (500 + s * 120, 530), (500 + s * 165, 500)), rayons: [22, 24, 18]).contour) + Trace.pleine(.rond(500 + s * 175, 494, 20, 20))
        }
        t += Trace.pleine(.souple(ferme: true, (445, 455), (555, 455), (580, 540), (625, 630), (500, 650), (375, 630), (420, 540)))
        t += Trace.traits(.souple((392, 600), (500, 620), (608, 600))) + Trace.pleine(.trait((500, 480), (450, 460), (450, 505), (500, 480))) + Trace.pleine(.trait((500, 480), (550, 460), (550, 505), (500, 480))) + Trace.pleine(.rond(500, 481, 11, 11))
        // Visage large, menton petit.
        t += Trace.pleine(.souple(ferme: true, (500, 130), (640, 180), (685, 290), (650, 380), (570, 440), (500, 455), (430, 440), (350, 380), (315, 290), (360, 180)))
        for s in [CGFloat(-1), 1] { t += oeil(500 + s * 95, 315, 50, 62, s) + [Trace(forme: .rond(500 + s * 138, 393, 26, 13), encre: .aplatAccent)] }
        t += Trace.traits(.souple((478, 395), (500, 410), (522, 395)))
        let frange = Forme.ligne(Forme.souple((302, 330), (300, 190), (390, 85), (500, 62), (610, 85), (700, 190), (698, 330)).points + meches([(698, 330), (650, 215), (610, 262), (580, 190), (530, 255), (490, 180), (440, 258), (410, 190), (375, 262), (350, 215), (302, 330)]))
        t += Trace.pleine(frange) + Trace.fins(.souple((430, 90), (405, 130), (400, 175)), .souple((570, 90), (595, 130), (600, 175)), .souple((500, 80), (495, 120), (492, 160)))
        return t
    }()

    static let expressions: [Trace] = {
        var t: [Trace] = []
        func tete(_ x: CGFloat, _ y: CGFloat) -> [Trace] {
            var v = Trace.pleine(.souple(ferme: true, (x, y - 125), (x + 110, y - 85), (x + 128, y + 10), (x + 90, y + 95), (x, y + 145), (x - 90, y + 95), (x - 128, y + 10), (x - 110, y - 85)))
            v += Trace.pleine(.ligne(meches([(x - 132, y + 20), (x - 165, y - 60), (x - 125, y - 70), (x - 110, y - 150), (x - 55, y - 125), (x - 5, y - 175), (x + 35, y - 130), (x + 100, y - 160), (x + 115, y - 85), (x + 165, y - 55), (x + 132, y + 20), (x + 105, y - 65), (x + 60, y - 30), (x + 30, y - 85), (x - 15, y - 25), (x - 45, y - 85), (x - 85, y - 30), (x - 105, y - 65), (x - 132, y + 20)])))
            return v
        }
        // Joie : yeux fermés en arc, grande bouche.
        t += tete(270, 195) + Trace.traits(.arrondi((190, 215), (205, 178), (235, 178), (250, 215)), .arrondi((290, 215), (305, 178), (335, 178), (350, 215))) + Trace.pleine(.souple(ferme: true, (225, 250), (315, 250), (300, 300), (270, 315), (240, 300))) + [Trace(forme: .rond(185, 245, 20, 11), encre: .aplatAccent), Trace(forme: .rond(355, 245, 20, 11), encre: .aplatAccent)]
        // Colère : sourcils plongeants, dents serrées, veine.
        t += tete(730, 195) + sourcil((645, 168), (680, 182), (712, 208), 11) + sourcil((815, 168), (780, 182), (748, 208), 11)
        for s in [CGFloat(-1), 1] { t += Trace.traits(.arrondi((730 + s * 25, 215), (730 + s * 45, 245), (730 + s * 80, 240), (730 + s * 80, 195))) + Trace.gris(0.95, .rond(730 + s * 52, 215, 9, 13)) }
        t += Trace.pleine(.trait((690, 270), (770, 270), (780, 305), (680, 305), (690, 270))) + Trace.fins(.trait((710, 270), (707, 305)), .trait((730, 270), (730, 305)), .trait((750, 270), (753, 305)), .trait((684, 288), (776, 288)))
        t += Trace.accents(.souple((868, 95), (880, 112), (900, 105)), .souple((905, 78), (890, 92), (900, 105)), .souple((868, 95), (882, 85), (878, 65)), .souple((905, 78), (890, 78), (878, 65)))
        // Surprise : pupilles minuscules, petite bouche.
        t += tete(270, 570)
        for s in [CGFloat(-1), 1] { t += Trace.pleine(.rond(270 + s * 52, 580, 34, 40)) + Trace.gris(0.95, .rond(270 + s * 52, 580, 8, 9)) + Trace.traits(.souple((270 + s * 28, 522), (270 + s * 55, 510), (270 + s * 82, 522))) }
        t += Trace.pleine(.rond(270, 660, 20, 25)) + Trace.traits(.trait((95, 470), (55, 445)), .trait((85, 520), (40, 515)), .trait((445, 470), (485, 445)), .trait((455, 520), (500, 515)))
        // Gêne : yeux qui fuient, joues hachurées, goutte.
        t += tete(730, 570)
        for s in [CGFloat(-1), 1] { t += Trace.gris(0.95, .rond(742 + s * 50, 580, 12, 20)) + Trace.traits(.souple((730 + s * 50 - 32, 562), (730 + s * 50, 548), (730 + s * 50 + 32, 562))) + Trace.accents(.trait((730 + s * 80 - 14, 635), (730 + s * 80 - 4, 612)), .trait((730 + s * 80, 635), (730 + s * 80 + 10, 612)), .trait((730 + s * 80 + 14, 635), (730 + s * 80 + 24, 612))) }
        return t + Trace.traits(.souple((700, 655), (712, 645), (724, 657), (738, 645), (752, 657), (762, 648))) + Trace.pleine(.souple(ferme: true, (890, 440), (912, 485), (890, 510), (868, 485)))
    }()

    // MARK: 9-12 ans

    static func visage(dur: Bool) -> [Trace] {
        let menton: CGFloat = dur ? 512 : 498
        var t = Trace.pleine(.souple(ferme: true, (352, 300), (335, 285), (328, 320), (345, 370), (365, 375))) + Trace.pleine(.souple(ferme: true, (648, 300), (665, 285), (672, 320), (655, 370), (635, 375)))
        t += Trace.pleine(Galerie.symetrique([.souple((500, 90), (600, 120), (650, 220), (648, 330), (625, 405), (575, 460), (520, menton), (500, menton + 3))]))
        for s in [CGFloat(-1), 1] {
            t += dur ? oeil(500 + s * 78, 330, 44, 34, s, dur: true, iris: 0.46) : oeil(500 + s * 80, 330, 47, 50, s)
            t += dur ? sourcil((500 + s * 28, 291), (500 + s * 75, 272), (500 + s * 128, 268), 13) : sourcil((500 + s * 45, 262), (500 + s * 85, 248), (500 + s * 125, 260), 5)
        }
        t += Trace.traits(.trait((506, 385), (496, 404), (507, 406)))
        return t + (dur ? Trace.traits(.souple((462, 443), (500, 440), (542, 432))) + Trace.fins(.trait((488, 456), (512, 455))) : Trace.traits(.souple((475, 434), (500, 446), (525, 434))) + Trace.fins(.trait((492, 456), (508, 456))))
    }

    static let heros: [Trace] = {
        var t = Trace.pleine(.ligne(Forme.souple((440, 440), (440, 545), (395, 590), (270, 630), (200, 742)).points + Forme.souple((800, 742), (730, 630), (605, 590), (560, 545), (560, 440)).points))
        t += Trace.hachurer(.souple(ferme: true, (442, 470), (500, 515), (558, 470), (560, 550), (500, 575), (440, 540)), angle: 0.6, pas: 9)
        t += visage(dur: true)
        // Col haut de la veste.
        t += Trace.pleine(.trait((432, 520), (365, 560), (345, 640), (490, 742), (500, 690), (432, 520))) + Trace.pleine(.trait((568, 520), (635, 560), (655, 640), (510, 742), (500, 690), (568, 520)))
        t += Trace.traits(.trait((500, 690), (500, 742)), .souple((290, 625), (315, 680), (320, 742)), .souple((710, 625), (685, 680), (680, 742))) + Trace.hachurer(.trait((640, 575), (655, 640), (510, 742), (500, 690), (640, 575)), angle: 2.2, pas: 10)
        let cheveux: [P] = [(350, 345), (262, 372), (315, 275), (205, 240), (318, 188), (240, 90), (385, 112), (385, 18), (470, 78), (545, 10), (570, 78), (690, 28), (655, 118), (782, 100), (695, 190), (808, 235), (693, 270), (750, 372), (650, 345),
                             (642, 235), (612, 300), (585, 200), (548, 305), (510, 190), (462, 312), (440, 205), (402, 300), (372, 225), (350, 345)]
        t += Trace.pleine(.ligne(meches(cheveux)))
        // Masse sombre d'un seul côté, reflets suivant les mèches.
        t += Trace.hachurer(.ligne(meches([(650, 345), (642, 235), (660, 160), (700, 110), (782, 100), (695, 190), (808, 235), (693, 270), (750, 372), (650, 345)])), angle: 2.5, pas: 9)
        for (a, b, c) in [((470, 95), (445, 140), (440, 190)), ((400, 125), (390, 165), (385, 205)), ((565, 95), (572, 140), (570, 185)), ((330, 200), (300, 215), (262, 225)), ((335, 270), (320, 305), (300, 335)), ((500, 90), (505, 130), (505, 170)), ((350, 140), (320, 125), (290, 110))] as [(P, P, P)] { t += Trace.fins(.souple(a, b, c)) }
        return t + Trace.pleine(.ovale(603, 402, 21, 9, angle: -0.7)) + Trace.fins(.trait((595, 401), (603, 409)), .trait((603, 394), (611, 402)))
    }()

    static let regards: [Trace] = {
        var t: [Trace] = []
        func paire(_ x: CGFloat, _ y: CGFloat, _ d: (CGFloat) -> [Trace]) { for s in [CGFloat(-1), 1] { t += DessinsCours.deplacer(d(s), 1, x, y) } }
        paire(260, 140) { s in oeil(s * 100, 0, 66, 70, s) + sourcil((s * 50, -108), (s * 105, -122), (s * 165, -105), 7) }
        paire(740, 140) { s in oeil(s * 100, 10, 70, 42, s, dur: true, iris: 0.42) + sourcil((s * 32, -28), (s * 95, -68), (s * 178, -84), 17) }
        // Doux, à demi fermé.
        paire(260, 385) { s in
            oeil(s * 100, 0, 66, 58, s) + [Trace(forme: .ligne([CGPoint(x: s * 20, y: -90), CGPoint(x: s * 195, y: -90), CGPoint(x: s * 195, y: 6), CGPoint(x: s * 182, y: 4), CGPoint(x: s * 135, y: -14), CGPoint(x: s * 80, y: -15), CGPoint(x: s * 30, y: -2), CGPoint(x: s * 20, y: -2)]), encre: .papier)]
                + Trace.gris(0.95, .ligne(Forme.souple((s * 30, 2), (s * 80, -22), (s * 135, -20), (s * 182, 10)).points + Forme.souple((s * 182, 10), (s * 135, -6), (s * 80, -8), (s * 30, 2)).points)) + sourcil((s * 48, -68), (s * 100, -76), (s * 165, -58), 7)
        }
        // Larmes : reflets nombreux et bord mouillé.
        paire(740, 385) { s in
            oeil(s * 100, 0, 66, 68, s) + [Trace(forme: .rond(s * 100 + 14, -14, 9, 12), encre: .papier), Trace(forme: .rond(s * 100 - 20, 30, 10, 9), encre: .papier)] + sourcil((s * 38, -112), (s * 95, -104), (s * 160, -80), 8)
                + Trace.pleine(.souple(ferme: true, (s * 150, 44), (s * 164, 82), (s * 150, 100), (s * 136, 82))) + Trace.pleine(.souple(ferme: true, (s * 62, 62), (s * 71, 88), (s * 62, 100), (s * 53, 88)))
        }
        // Chat : pupille en fente.
        paire(260, 620) { s in
            let f = Forme.souple(ferme: true, (s * 30, 22), (s * 80, -34), (s * 178, -52), (s * 150, 22), (s * 90, 42))
            return Trace.pleine(f) + Trace.gris(0.25, .rond(s * 102, -3, 34, 36)) + Trace.traits(.rond(s * 102, -3, 34, 36)) + Trace.gris(0.95, .rond(s * 102, -3, 7, 30)) + [Trace(forme: .rond(s * 102 - 14, -18, 8, 9), encre: .papier)]
                + Trace.gris(0.95, .ligne(Forme.souple((s * 22, 30), (s * 80, -40), (s * 188, -66)).points + Forme.souple((s * 188, -66), (s * 85, -24), (s * 22, 30)).points)) + sourcil((s * 40, -60), (s * 100, -96), (s * 180, -112), 8)
        }
        // Vide : grand iris sans reflet.
        paire(740, 620) { s in
            Trace.pleine(.souple(ferme: true, (s * 36, 0), (s * 70, -48), (s * 130, -48), (s * 168, 0), (s * 130, 48), (s * 70, 48))) + Trace.gris(0.4, .rond(s * 102, 0, 42, 45)) + Trace.traits(.rond(s * 102, 0, 42, 45), .rond(s * 102, 0, 27, 29), .rond(s * 102, 0, 12, 13)) + sourcil((s * 50, -84), (s * 105, -88), (s * 162, -84), 8)
        }
        return t
    }()

    static let eleve: [Trace] = {
        var t = Trace.pleine(.ligne(Forme.souple((500, 45), (640, 75), (725, 190), (740, 350), (725, 500), (760, 640), (730, 742)).points + Forme.souple((270, 742), (240, 640), (275, 500), (260, 350), (275, 190), (360, 75), (500, 45)).points))
        t += Trace.pleine(.ligne(Forme.souple((450, 440), (450, 540), (415, 575), (330, 605), (285, 742)).points + Forme.souple((715, 742), (670, 605), (585, 575), (550, 540), (550, 440)).points))
        t += Trace.hachurer(.souple(ferme: true, (452, 465), (500, 502), (548, 465), (550, 520), (500, 550), (450, 520)), angle: 0.6, pas: 9)
        // Col marin et nœud.
        t += Trace.pleine(.trait((432, 562), (345, 600), (335, 668), (500, 690), (432, 562))) + Trace.pleine(.trait((568, 562), (655, 600), (665, 668), (500, 690), (568, 562)))
        t += Trace.fins(.trait((425, 582), (362, 610), (354, 655), (470, 672)), .trait((575, 582), (638, 610), (646, 655), (530, 672)))
        for s in [CGFloat(-1), 1] { t += Trace.pleine(.souple(ferme: true, (500, 685), (500 + s * 70, 650), (500 + s * 85, 695), (500 + s * 55, 720))) + Trace.pleine(.trait((500, 700), (500 + s * 45, 742), (500 + s * 12, 742), (500, 700))) + Trace.fins(.trait((500 + s * 18, 688), (500 + s * 55, 680))) }
        t += Trace.pleine(.rond(500, 690, 17, 18)) + visage(dur: false)
        t += [Trace(forme: .rond(405, 402, 26, 11), encre: .aplatAccent), Trace(forme: .rond(595, 402, 26, 11), encre: .aplatAccent)]
        // Frange, puis deux longues mèches devant les épaules.
        let frange = Forme.ligne(Forme.souple((330, 330), (325, 190), (395, 90), (500, 60), (605, 90), (675, 190), (670, 330)).points + meches([(670, 330), (628, 205), (598, 285), (565, 195), (530, 292), (500, 190), (462, 290), (435, 195), (398, 285), (372, 205), (330, 330)]))
        for s in [CGFloat(-1), 1] {
            let m = Forme.ligne(Forme.souple((500 + s * 135, 200), (500 + s * 182, 330), (500 + s * 178, 480), (500 + s * 205, 610), (500 + s * 170, 715)).points + Forme.souple((500 + s * 170, 715), (500 + s * 160, 600), (500 + s * 148, 470), (500 + s * 152, 340), (500 + s * 118, 220)).points)
            t += Trace.pleine(m) + Trace.fins(.souple((500 + s * 158, 300), (500 + s * 166, 450), (500 + s * 184, 600)))
            for i in 0..<4 { let k: CGFloat = CGFloat(i) * 11; t += Trace.fins(.souple((500 + s * (200 + k), 250 + k * 2), (500 + s * (205 + k), 420), (500 + s * (205 + k), 560), (500 + s * (222 + k * 0.6), 690))) }
        }
        t += Trace.pleine(frange)
        // Anneau de lumière dans les cheveux.
        for i in 0..<15 where i != 7 {
            let u: CGFloat = CGFloat(i - 7) / 7
            t += Trace.fins(.trait((500 + u * 150, 118 + u * u * 55), (500 + u * 158, 150 + u * u * 60 + (i % 2 == 0 ? 14 : 0))))
        }
        t += Trace.pleine(.souple(ferme: true, (640, 120), (600, 75), (610, 135))) + Trace.pleine(.souple(ferme: true, (640, 120), (690, 90), (680, 150))) + Trace.pleine(.rond(642, 121, 12, 12))
        return t
    }()

    // MARK: Ados et adultes

    static let mecha: [Trace] = {
        var t: [Trace] = []
        func bloc(_ c: P..., gris: CGFloat? = nil) {
            for s in [CGFloat(1), -1] {
                let f = Forme.ligne((c + [c[0]]).map { CGPoint(x: 500 + s * $0.0, y: $0.1) })
                t += Trace.pleine(f)
                if let g = gris { t += Trace.gris(g, f) }
            }
        }
        func traits(_ c: P...) { for s in [CGFloat(1), -1] { t += Trace.fins(.ligne(c.map { CGPoint(x: 500 + s * $0.0, y: $0.1) })) } }
        // Réacteurs, épaules, buste.
        bloc((180, 470), (260, 180), (330, 210), (300, 480)); bloc((262, 185), (285, 120), (335, 140), (330, 210), gris: 0.45); traits((215, 400), (285, 225)); traits((240, 430), (300, 245))
        bloc((175, 480), (300, 430), (440, 470), (470, 600), (450, 742), (270, 742), (190, 640)); bloc((300, 430), (440, 470), (425, 510), (290, 475), gris: 0.3)
        traits((215, 510), (285, 490), (420, 525), (440, 600)); bloc((300, 560), (400, 575), (405, 650), (310, 645), gris: 0.55); traits((285, 700), (445, 700))
        bloc((0, 560), (110, 520), (215, 560), (235, 742), (0, 742)); bloc((45, 600), (175, 590), (185, 650), (60, 670), gris: 0.6); for i in 0..<4 { let y: CGFloat = 606 + CGFloat(i) * 14; traits((54, y), (178, y - 6)) }
        t += Trace.pleine(.rond(500, 700, 38, 38)) + Trace.gris(0.25, .rond(500, 700, 26, 26)) + Trace.traits(.rond(500, 700, 26, 26))
        // Cou et col.
        bloc((0, 440), (70, 440), (85, 545), (0, 560), gris: 0.75); bloc((85, 545), (120, 440), (170, 470), (150, 540))
        // Casque.
        bloc((130, 200), (185, 210), (190, 330), (150, 400), (125, 380)); bloc((150, 235), (175, 240), (175, 320), (150, 330), gris: 0.6)
        bloc((0, 95), (75, 110), (130, 175), (145, 300), (125, 410), (60, 480), (0, 480)); bloc((0, 80), (28, 88), (34, 220), (0, 245)); traits((52, 118), (62, 215), (125, 205))
        // Visière d'une seule pièce, avec ses capteurs.
        bloc((0, 285), (138, 235), (142, 290), (100, 325), (0, 345), gris: 0.92)
        for s in [CGFloat(1), -1] { for k in [CGFloat(22), 58, 94] { t += [Trace(forme: .ligne([(k, 300 - k * 0.3), (k + 22, 293 - k * 0.3), (k + 18, 311 - k * 0.3), (k, 318 - k * 0.3), (k, 300 - k * 0.3)].map { CGPoint(x: 500 + s * $0.0, y: $0.1) }), encre: .papier)] } }
        // Masque arrondi à trois grilles.
        bloc((0, 362), (60, 356), (102, 340), (106, 405), (50, 468), (0, 478)); for i in 0..<5 { let y: CGFloat = 385 + CGFloat(i) * 15; traits((0, y), (62 - CGFloat(i) * 5, y - 6)) }
        // Corne centrale et oreilles couchées vers l'arrière.
        bloc((0, 22), (13, 70), (30, 215), (0, 262)); bloc((0, 60), (5, 90), (12, 200), (0, 225), gris: 0.5)
        bloc((150, 225), (188, 212), (252, 70), (214, 92), gris: 0.3); bloc((82, 125), (118, 160), (150, 95), (112, 72)); traits((95, 128), (125, 88))
        for s in [CGFloat(1), -1] { t += Trace.hachurer(.ligne([(260, 190), (330, 215), (302, 475), (255, 450)].map { CGPoint(x: 500 + s * $0.0, y: $0.1) }), angle: 1.2, pas: 11) }
        t += Trace.hachurer(.ligne([(600, 122), (630, 175), (645, 222), (560, 235), (585, 180)].map { CGPoint(x: $0.0, y: $0.1) }), angle: 2.3, pas: 9)
        t += Trace.hachurer(.ligne([(608, 335), (645, 300), (625, 410), (565, 474), (606, 400)].map { CGPoint(x: $0.0, y: $0.1) }), angle: 2.3, pas: 8)
        return t
    }()

    static let sabreuse: [Trace] = {
        var t: [Trace] = []
        // Lignes de vitesse vers un point, derrière la figure.
        for i in 0..<64 {
            let a: CGFloat = CGFloat(i) / 64 * 2 * CGFloat.pi + 0.03 * sin(CGFloat(i) * 7)
            let c: CGFloat = cos(a), s: CGFloat = sin(a)
            let bord: CGFloat = min(485 / max(0.001, abs(c)), 360 / max(0.001, abs(s)))
            let debut: CGFloat = min(bord - 25, 285 + 60 * abs(sin(CGFloat(i) * 2.7)))
            t += Trace.fins(.trait((500 + c * debut, 375 + s * debut), (500 + c * bord, 375 + s * bord)))
        }
        // Écharpe au vent.
        t += Trace.pleine(.souple(ferme: true, (520, 215), (430, 175), (330, 200), (230, 140), (95, 165), (180, 190), (110, 240), (230, 215), (330, 265), (430, 235), (515, 250)))
        t += Trace.fins(.souple((495, 225), (420, 205), (330, 232), (225, 175)))
        // Jambe arrière, puis jambe avant pliée, dans un pantalon large.
        t += Trace.pleine(.souple(ferme: true, (190, 560), (140, 585), (105, 640), (125, 650), (185, 610), (225, 590))) + Trace.pleine(.ligne(Forme.souple((420, 395), (330, 440), (240, 500), (170, 545)).points + Forme.souple((225, 625), (330, 590), (430, 530), (500, 480)).points + [CGPoint(x: 420, y: 395)]))
        t += Trace.fins(.souple((420, 430), (320, 490), (205, 575)), .souple((450, 470), (350, 540), (240, 600)))
        t += Trace.pleine(.souple(ferme: true, (610, 625), (600, 670), (640, 690), (715, 692), (700, 665), (660, 640))) + Trace.pleine(.ligne(Forme.souple((440, 400), (540, 390), (660, 410), (730, 460), (715, 540), (690, 645)).points + Forme.souple((585, 640), (590, 560), (580, 510), (500, 510), (430, 480)).points + [CGPoint(x: 440, y: 400)]))
        t += Trace.fins(.souple((520, 430), (620, 440), (680, 490), (660, 640)), .souple((560, 460), (630, 480), (635, 560), (625, 640)), .souple((690, 440), (705, 500), (680, 580)))
        // Buste penché vers l'avant.
        t += Trace.pleine(.souple(ferme: true, (500, 220), (590, 215), (625, 270), (590, 350), (560, 420), (430, 415), (450, 340), (470, 270)))
        t += Trace.traits(.souple((560, 220), (555, 290), (490, 370)), .souple((525, 222), (560, 270), (580, 340)))
        t += Trace.pleine(.trait((432, 375), (572, 385), (562, 428), (425, 418), (432, 375))) + Trace.fins(.trait((430, 397), (567, 407)))
        // Sabre, derrière les mains.
        t += Trace.pleine(.ligne(Forme.souple((735, 262), (830, 180), (915, 80), (955, 18)).points + Forme.souple((955, 18), (930, 95), (845, 195), (748, 276)).points)) + Trace.fins(.souple((742, 266), (838, 185), (925, 85)))
        t += Trace.pleine(.ligne([CGPoint(x: 738, y: 262), CGPoint(x: 752, y: 276), CGPoint(x: 660, y: 360), CGPoint(x: 646, y: 346), CGPoint(x: 738, y: 262)])) + Trace.pleine(.ovale(745, 268, 9, 27, angle: 0.8))
        // Bras et manches larges.
        t += Trace.pleine(.souple(ferme: true, (500, 235), (470, 290), (490, 370), (560, 410), (640, 375), (625, 335), (570, 330), (550, 280))) + Trace.fins(.souple((500, 290), (520, 350), (590, 372)))
        t += Trace.pleine(.rond(655, 348, 22, 20)) + Trace.fins(.trait((645, 335), (662, 352)), .trait((655, 330), (670, 345)))
        t += Trace.pleine(.souple(ferme: true, (595, 220), (660, 245), (720, 300), (715, 335), (680, 355), (640, 325), (590, 290))) + Trace.fins(.souple((625, 262), (665, 295), (690, 335)))
        t += Trace.pleine(.rond(708, 304, 22, 20)) + Trace.fins(.trait((698, 290), (715, 307)), .trait((708, 286), (723, 301)))
        // Tête de trois quarts, cheveux tirés vers l'arrière.
        t += Trace.pleine(.ligne(meches([(505, 80), (400, 35), (450, 85), (310, 65), (430, 125), (320, 150), (470, 165)], 0.2))) + Trace.pleine(.trait((530, 180), (585, 185), (585, 230), (535, 235), (530, 180)))
        t += Trace.pleine(.souple(ferme: true, (505, 100), (580, 75), (632, 110), (640, 150), (632, 185), (604, 215), (560, 200), (520, 170)))
        t += Trace.traits(.souple((570, 149), (586, 143), (606, 147))) + Trace.gris(0.95, .rond(592, 154, 6, 9)) + Trace.traits(.souple((620, 147), (628, 142), (637, 144))) + Trace.gris(0.95, .rond(629, 152, 4, 8))
        t += sourcil((563, 133), (585, 125), (608, 134), 6) + sourcil((618, 133), (630, 124), (640, 122), 5) + Trace.fins(.trait((617, 160), (622, 173), (615, 175)), .trait((598, 191), (618, 188)))
        t += Trace.pleine(.ligne(meches([(500, 150), (480, 90), (530, 55), (600, 45), (650, 85), (648, 130), (628, 95), (610, 132), (595, 95), (570, 138), (555, 100), (535, 160), (528, 125), (520, 185), (500, 150)], 0.1)))
        t += Trace.fins(.souple((600, 60), (550, 65), (505, 100)), .souple((580, 75), (545, 85), (515, 125)), .souple((480, 95), (420, 78), (360, 72)), .souple((480, 130), (420, 128), (365, 138)))
        t += Trace.pleine(.souple(ferme: true, (505, 200), (560, 205), (608, 222), (600, 250), (545, 245), (498, 232)))
        // Ombres du côté opposé à la lumière.
        t += Trace.hachurer(.souple(ferme: true, (175, 560), (330, 505), (440, 450), (495, 480), (430, 528), (330, 588), (225, 622)), angle: 2.4, pas: 10) + Trace.hachurer(.souple(ferme: true, (590, 560), (580, 510), (640, 480), (660, 540), (640, 640), (588, 638)), angle: 2.4, pas: 10)
        return t
    }()

    /// Garde ce qui tombe dans un rectangle.
    static func couper(_ t: [Trace], _ r: CGRect) -> [Trace] {
        var sortie: [Trace] = []
        for u in t {
            let p = u.forme.points
            if u.encre.estSurface {
                var q = p
                let bords: [((CGPoint) -> Bool, (CGPoint, CGPoint) -> CGPoint)] = [
                    ({ $0.x >= r.minX }, { a, b in CGPoint(x: r.minX, y: a.y + (b.y - a.y) * (r.minX - a.x) / (b.x - a.x)) }), ({ $0.x <= r.maxX }, { a, b in CGPoint(x: r.maxX, y: a.y + (b.y - a.y) * (r.maxX - a.x) / (b.x - a.x)) }),
                    ({ $0.y >= r.minY }, { a, b in CGPoint(x: a.x + (b.x - a.x) * (r.minY - a.y) / (b.y - a.y), y: r.minY) }), ({ $0.y <= r.maxY }, { a, b in CGPoint(x: a.x + (b.x - a.x) * (r.maxY - a.y) / (b.y - a.y), y: r.maxY) })]
                for (dedans, croise) in bords {
                    var n: [CGPoint] = []
                    for i in q.indices {
                        let a = q[i], b = q[(i + 1) % q.count]
                        if dedans(a) { n.append(a) }
                        if dedans(a) != dedans(b) { n.append(croise(a, b)) }
                    }
                    q = n
                }
                if q.count > 2 { sortie.append(Trace(forme: .ligne(q), encre: u.encre)) }
            } else {
                var morceau: [CGPoint] = []
                func finir() { if morceau.count > 1 { sortie.append(Trace(forme: .ligne(morceau), encre: u.encre)) }; morceau = [] }
                for i in 0..<max(0, p.count - 1) {
                    let a = p[i], b = p[i + 1], n = max(1, Int(hypot(b.x - a.x, b.y - a.y) / 3))
                    for j in 0...n {
                        let k: CGFloat = CGFloat(j) / CGFloat(n), c = CGPoint(x: a.x + (b.x - a.x) * k, y: a.y + (b.y - a.y) * k)
                        if r.contains(c) { morceau.append(c) } else { finir() }
                    }
                }
                finir()
            }
        }
        return sortie
    }

    static let planche: [Trace] = {
        var t: [Trace] = []
        func cas(_ x: CGFloat, _ y: CGFloat, _ l: CGFloat, _ h: CGFloat, _ d: [Trace]) { t += couper(d, CGRect(x: x, y: y, width: l, height: h)) + Trace.traits(.rectangle(x, y, l, h)) }
        // 1. La ville sous la pluie.
        var ville: [Trace] = []
        for (i, b) in ([(30, 150, 90), (115, 95, 80), (190, 170, 70), (255, 60, 95), (345, 130, 85), (425, 185, 70)] as [(CGFloat, CGFloat, CGFloat)]).enumerated() {
            ville += Trace.pleine(.rectangle(b.0, b.1, b.2, 300)) + (i % 2 == 0 ? Trace.gris(0.3, .rectangle(b.0, b.1, b.2, 300)) : [])
            for a in 0..<3 { for e in 0..<5 where (a * 3 + e * 2 + i) % 4 != 0 { ville += Trace.gris(0.75, .rectangle(b.0 + 12 + CGFloat(a) * (b.2 - 24) / 3, b.1 + 18 + CGFloat(e) * 34, 13, 18)) } }
        }
        for i in 0..<34 { let x: CGFloat = 40 + CGFloat((i * 137) % 470), y: CGFloat = 35 + CGFloat((i * 71) % 230); ville += Trace.fins(.trait((x + 10, y), (x, y + 38))) }
        cas(30, 25, 470, 270, ville)
        // 2. Le regard, en très gros plan.
        cas(520, 25, 450, 270, DessinsCours.deplacer(heros, 1.55, -30, -350))
        // 3. L'élan, grande case.
        cas(30, 315, 610, 410, DessinsCours.deplacer(sabreuse, 0.68, -5, 268))
        // 4. La réponse.
        cas(660, 315, 310, 410, DessinsCours.deplacer(eleve, 0.68, 475, 290))
        // Bulles vides : à toi d'écrire l'histoire.
        t += Trace.pleine(.souple(ferme: true, (110, 48), (200, 50), (225, 80), (190, 112), (100, 112), (62, 82)))
        let bulle = Forme.ligne((0...28).map { (i: Int) -> CGPoint in
            let a: CGFloat = CGFloat(i) / 28 * 2 * CGFloat.pi, r: CGFloat = i % 2 == 0 ? 1 : 0.76
            return CGPoint(x: 128 + 86 * r * cos(a), y: 385 + 54 * r * sin(a))
        })
        return t + Trace.pleine(bulle)
    }()
}
