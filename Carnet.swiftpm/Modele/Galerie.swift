import Foundation

/// Dessins propres à la bibliothèque de modèles.
enum Galerie {
    /// Une forme et son reflet de l'autre côté de l'axe vertical.
    private static func paire(_ f: Forme...) -> [Trace] {
        f.flatMap { Trace.traits($0, $0.miroir) }
    }

    /// Arc de cercle, angles en fractions de tour, 0 à droite, sens des aiguilles d'une montre.
    private static func arc(_ x: CGFloat, _ y: CGFloat, _ rx: CGFloat, _ ry: CGFloat, _ de: CGFloat, _ a: CGFloat) -> Forme {
        .ligne((0...40).map { (i: Int) -> CGPoint in
            let t: CGFloat = (de + (a - de) * CGFloat(i) / 40) * 2 * CGFloat.pi
            return CGPoint(x: x + rx * cos(t), y: y + ry * sin(t))
        })
    }

    // MARK: Animaux

    static let escargot: [Trace] = {
        let spirale = Forme.ligne((0...120).map { (i: Int) -> CGPoint in
            let part: CGFloat = CGFloat(i) / 120
            let a: CGFloat = part * 5 * CGFloat.pi
            let r: CGFloat = 8 + 125 * part
            return CGPoint(x: 570 + r * cos(a), y: 385 + r * sin(a))
        })
        let corps = Forme.souple(ferme: true, (255, 330), (310, 300), (365, 340), (385, 460), (480, 535), (700, 540), (870, 575),
                                 (700, 592), (420, 592), (300, 545), (250, 430))
        return Trace.traits(.trait((285, 305), (260, 220)), .trait((330, 312), (350, 225)), .rond(258, 206, 14, 14), .rond(353, 211, 14, 14))
            + Trace.pleine(corps) + Trace.pleine(.rond(570, 385, 165, 165))
            + Trace.traits(spirale, .rond(290, 360, 9, 11), .arrondi((262, 405), (275, 425), (300, 425), (315, 408)))
    }()

    static let ours: [Trace] = Trace.silhouette(.rond(320, 210, 85, 85), .rond(680, 210, 85, 85), .rond(500, 390, 260, 245))
        + paire(.rond(320, 210, 42, 42), .rond(405, 345, 16, 20))
        + Trace.traits(.rond(500, 470, 115, 90), .rond(500, 425, 38, 26), .trait((500, 451), (500, 490)),
                       .arrondi((500, 490), (485, 525), (450, 522), (440, 500)), .arrondi((500, 490), (515, 525), (550, 522), (560, 500)))

    static let coccinelle: [Trace] = paire(.trait((300, 340), (215, 290)), .trait((275, 430), (180, 430)), .trait((300, 520), (215, 575)),
                                           .arrondi((460, 160), (445, 110), (420, 85), (390, 85)))
        + Trace.pleine(.rond(500, 225, 105, 85)) + Trace.pleine(.rond(500, 430, 230, 205))
        + Trace.traits(.trait((500, 225), (500, 635))) + paire(.rond(400, 340, 32, 32), .rond(355, 460, 36, 36), .rond(430, 545, 28, 28), .rond(462, 190, 9, 11))

    private static let hibouSansPlumes: [Trace] = Trace.silhouette(.rond(500, 380, 190, 245), .trait((330, 260), (320, 110), (450, 170), (330, 260)),
                                                 .trait((670, 260), (680, 110), (550, 170), (670, 260)))
        + paire(.rond(420, 270, 72, 72), .rond(428, 275, 28, 30), .arrondi((318, 320), (240, 420), (270, 540), (375, 565)),
                .arrondi((425, 618), (415, 660), (440, 660), (442, 624)), .arrondi((445, 624), (440, 662), (468, 662), (465, 626)))
        + Trace.traits(.trait((475, 315), (525, 315), (500, 365), (475, 315)), .trait((180, 650), (820, 650)), .trait((180, 685), (820, 685)))

    static let hibou: [Trace] = {
        var t = hibouSansPlumes
        for rang in 0..<3 {
            let decale = rang % 2 == 1
            for i in 0..<(decale ? 2 : 3) {
                let x: CGFloat = 410 + CGFloat(i) * 60 + (decale ? 30 : 0)
                let y: CGFloat = 410 + CGFloat(rang) * 50
                t += Trace.traits(.arrondi((x, y), (x + 5, y + 40), (x + 55, y + 40), (x + 60, y)))
            }
        }
        return t
    }()

    static let tortue: [Trace] = Trace.pleine(.souple(ferme: true, (735, 440), (790, 330), (870, 310), (915, 360), (890, 425), (800, 485)))
        + Trace.pleine(.trait((160, 500), (90, 540), (190, 535), (160, 500)))
        + Trace.pleine(.arrondi((250, 500), (225, 650), (355, 650), (350, 500))) + Trace.pleine(.arrondi((620, 500), (620, 650), (745, 650), (720, 500)))
        + Trace.pleine(.ligne(arc(480, 500, 330, 290, 0.5, 1).points + [CGPoint(x: 150, y: 500)]))
        + Trace.traits(.arrondi((150, 500), (250, 550), (700, 550), (810, 500)), .rond(870, 355, 9, 11), .arrondi((870, 405), (885, 405), (895, 395), (905, 385)),
                       .trait((420, 300), (540, 300), (595, 390), (540, 480), (420, 480), (365, 390), (420, 300)),
                       .trait((420, 300), (380, 225)), .trait((540, 300), (580, 225)), .trait((595, 390), (775, 370)), .trait((365, 390), (185, 370)),
                       .trait((420, 480), (405, 530)), .trait((540, 480), (560, 532)))

    static let lapin: [Trace] = Trace.silhouette(.rond(440, 145, 38, 115), .rond(560, 145, 38, 115), .rond(500, 300, 120, 105), .rond(500, 520, 140, 145))
        + paire(.rond(440, 150, 17, 80), .rond(455, 285, 11, 15), .rond(415, 650, 70, 30), .arrondi((390, 440), (400, 510), (450, 510), (455, 450)),
                .trait((440, 325), (345, 310)), .trait((440, 337), (345, 347)))
        + Trace.traits(.trait((487, 315), (513, 315), (500, 332), (487, 315)), .arrondi((500, 332), (495, 352), (475, 352), (468, 342)),
                       .arrondi((500, 332), (505, 352), (525, 352), (532, 342)))

    static let pingouin: [Trace] = paire(.rond(430, 655, 65, 24)) + Trace.pleine(.arrondi((330, 320), (190, 430), (210, 540), (260, 540)))
        + Trace.pleine(Forme.arrondi((330, 320), (190, 430), (210, 540), (260, 540)).miroir)
        + Trace.pleine(.souple(ferme: true, (500, 80), (610, 125), (650, 250), (690, 450), (640, 610), (500, 650), (360, 610), (310, 450), (350, 250), (390, 125)))
        + Trace.traits(.souple(ferme: true, (500, 215), (560, 165), (610, 230), (590, 330), (630, 470), (590, 590), (500, 620), (410, 590), (370, 470), (410, 330), (390, 230), (440, 165)),
                       .trait((460, 280), (540, 280), (500, 330), (460, 280)))
        + paire(.rond(450, 235, 12, 16))

    static let baleine: [Trace] = Trace.silhouette(.souple(ferme: true, (140, 420), (200, 290), (370, 240), (560, 290), (720, 400), (800, 390), (790, 470), (640, 570), (400, 600), (210, 560)),
                                                   .souple(ferme: true, (770, 410), (790, 320), (740, 240), (830, 260), (870, 310), (940, 260), (950, 340), (880, 400), (810, 440)))
        + Trace.traits(.rond(270, 410, 11, 14), .arrondi((145, 460), (220, 520), (300, 510), (340, 470)),
                       .arrondi((430, 480), (440, 570), (500, 610), (545, 600)), .arrondi((430, 480), (510, 490), (550, 540), (545, 600)),
                       .arrondi((370, 235), (370, 160), (330, 120), (290, 150)), .arrondi((370, 235), (370, 160), (410, 120), (450, 150)),
                       .arrondi((210, 560), (290, 550), (370, 560), (410, 598)))

    static let canard: [Trace] = Trace.silhouette(.souple(ferme: true, (230, 430), (330, 440), (480, 400), (640, 400), (760, 330), (780, 440), (690, 550), (500, 590), (320, 560)), .rond(310, 280, 95, 90),
                                                  .trait((260, 330), (240, 460), (400, 460), (370, 340), (260, 330)))
        + Trace.pleine(.souple(ferme: true, (225, 275), (150, 275), (110, 305), (160, 325), (228, 312))) + Trace.traits(.trait((225, 296), (135, 302)), .rond(290, 255, 10, 13),
                       .arrondi((430, 450), (460, 560), (610, 550), (650, 440)), .arrondi((470, 460), (490, 520), (580, 510), (610, 450)),
                       .vague(90, 610, longueur: 820, hauteur: 16, bosses: 5), .vague(170, 665, longueur: 660, hauteur: 16, bosses: 4))

    static let elephant: [Trace] = Trace.pleine(.trait((700, 480), (705, 650), (780, 650), (785, 460))) + Trace.pleine(.trait((480, 500), (485, 650), (560, 650), (560, 500)))
        + Trace.silhouette(.rond(620, 350, 225, 175), .rond(330, 280, 135, 130),
                           .membre((x: 435, y: 400, l: 45), (x: 435, y: 660, l: 42)), .membre((x: 780, y: 380, l: 48), (x: 790, y: 660, l: 42)),
                           .souple(ferme: true, (215, 260), (190, 380), (180, 500), (140, 570), (90, 560), (85, 600), (150, 625), (225, 570), (250, 480), (290, 390)))
        + Trace.pleine(.souple(ferme: true, (380, 180), (480, 170), (540, 260), (510, 380), (430, 420), (385, 340)))
        + Trace.traits(.rond(290, 255, 9, 12), .arrondi((280, 385), (250, 440), (270, 470), (320, 465)), .arrondi((280, 385), (310, 400), (320, 440), (320, 465)),
                       .arrondi((843, 330), (890, 370), (890, 430), (875, 480)), .trait((875, 480), (862, 515)), .trait((875, 480), (888, 515)),
                       .arrondi((200, 420), (215, 430), (235, 430), (262, 425)), .arrondi((190, 480), (205, 490), (225, 490), (248, 482)))

    static let requin: [Trace] = Trace.silhouette(.souple(ferme: true, (100, 380), (230, 300), (430, 260), (620, 300), (800, 370), (800, 395), (620, 450), (430, 480), (240, 460)),
                                                  .souple(ferme: true, (430, 275), (500, 190), (560, 130), (565, 220), (590, 305)),
                                                  .souple(ferme: true, (780, 375), (850, 290), (925, 200), (890, 330), (880, 385), (900, 470), (930, 530), (850, 460), (780, 395)))
        + Trace.pleine(.souple(ferme: true, (390, 440), (430, 540), (500, 620), (500, 530), (480, 450)))
        + Trace.traits(.rond(215, 355, 10, 12), .arrondi((130, 405), (190, 440), (250, 430), (290, 395)),
                       .trait((165, 420), (178, 408), (192, 428), (207, 412), (222, 428), (238, 410), (252, 420)),
                       .arrondi((330, 330), (312, 360), (312, 390), (330, 415)), .arrondi((355, 328), (337, 360), (337, 390), (355, 418)), .arrondi((380, 326), (362, 360), (362, 390), (380, 420)),
                       .arrondi((290, 460), (430, 430), (620, 420), (790, 390)))

    // MARK: Personnages

    static let fantome: [Trace] = Trace.traits(
        .ligne(arc(500, 300, 200, 200, 0.5, 1).points + Forme.vague(700, 600, longueur: -400, hauteur: 38, bosses: 3).points + [CGPoint(x: 300, y: 300)]),
        .rond(500, 415, 30, 42)) + paire(.rond(430, 300, 24, 36), .arrondi((300, 380), (230, 370), (200, 420), (220, 460)))

    static let bonhommeDeNeige: [Trace] = Trace.pleine(.rond(500, 540, 175, 160)) + Trace.pleine(.rond(500, 340, 125, 115)) + Trace.pleine(.rond(500, 190, 90, 85))
        + Trace.pleine(.rectangle(440, 20, 120, 95)) + Trace.traits(.trait((390, 115), (610, 115)), .trait((495, 190), (585, 210), (497, 212), (495, 190)),
                       .arrondi((455, 230), (475, 258), (525, 258), (545, 230)), .rond(500, 320, 8, 8), .rond(500, 370, 8, 8), .rond(500, 480, 9, 9), .rond(500, 550, 9, 9))
        + paire(.rond(465, 170, 8, 10), .trait((385, 310), (240, 230)), .trait((285, 255), (270, 200)))

    static let robot: [Trace] = Trace.traits(.rectangle(385, 110, 230, 170), .rectangle(350, 310, 300, 230), .rectangle(465, 280, 70, 30), .trait((500, 110), (500, 60)), .rond(500, 45, 15, 15),
                                             .rectangle(440, 220, 120, 34), .trait((480, 220), (480, 254)), .trait((520, 220), (520, 254)), .rectangle(400, 350, 200, 90), .trait((415, 415), (450, 380), (485, 410), (525, 370), (585, 400)))
        + paire(.rond(445, 170, 28, 28), .rond(445, 170, 10, 10), .rectangle(365, 165, 20, 50), .trait((350, 340), (270, 400), (270, 480)), .trait((350, 375), (300, 415), (300, 480)),
                arc(285, 510, 34, 34, 0.9, 1.6), .rectangle(385, 540, 60, 90), .rectangle(360, 630, 100, 40), .rond(430, 490, 14, 14))

    static let pirate: [Trace] = Trace.silhouette(.rond(500, 400, 185, 215), .rond(310, 410, 30, 42), .rond(690, 410, 30, 42))
        + Trace.pleine(.souple(ferme: true, (230, 300), (290, 180), (420, 110), (500, 90), (580, 110), (710, 180), (770, 300), (620, 265), (500, 255), (380, 265)))
        + Trace.traits(.rond(500, 170, 30, 28), .trait((455, 205), (545, 235)), .trait((545, 205), (455, 235)), .rond(420, 375, 15, 20),
                       .souple(ferme: true, (535, 345), (580, 335), (625, 350), (615, 410), (580, 430), (545, 410)), .trait((535, 345), (400, 262)), .trait((625, 350), (675, 330)),
                       .arrondi((485, 400), (460, 455), (515, 465), (520, 440)), .arrondi((410, 510), (450, 575), (550, 575), (590, 510)), .trait((410, 510), (590, 510)), .rectangle(470, 510, 30, 26),
                       .trait((365, 440), (385, 490)), .rond(690, 475, 24, 24))

    static let monstre: [Trace] = Trace.traits(.trait((400, 150), (360, 60), (460, 125)), .trait((600, 150), (640, 60), (540, 125)))
        + Trace.pleine(.souple(ferme: true, (500, 115), (640, 150), (710, 280), (700, 430), (740, 590), (640, 640), (560, 600), (500, 645), (440, 600), (360, 640), (260, 590), (300, 430), (290, 280), (360, 150)))
        + Trace.traits(.rond(500, 270, 85, 85), .rond(505, 280, 36, 38), .arrondi((370, 420), (420, 530), (580, 530), (630, 420)), .arrondi((370, 420), (450, 445), (550, 445), (630, 420)),
                       .trait((430, 433), (445, 465), (462, 438)), .trait((538, 438), (555, 465), (570, 433)))
        + paire(.arrondi((297, 370), (220, 380), (180, 320), (190, 260)), .rond(340, 520, 14, 14), .rond(375, 560, 10, 10), .rond(330, 340, 11, 11))

    static let manga: [Trace] = paire(.trait((300, 330), (305, 440), (360, 560), (450, 650), (500, 675)), .arrondi((302, 375), (262, 350), (262, 450), (312, 470)),
                                      .souple((352, 385), (385, 352), (430, 350), (462, 380)), .souple((365, 455), (400, 478), (440, 470)), .rond(410, 412, 34, 50), .rond(410, 420, 15, 25), .rond(397, 385, 11, 14),
                                      .arrondi((350, 325), (385, 300), (425, 300), (460, 318)), .trait((352, 385), (335, 372)))
        + Trace.traits(.trait((498, 515), (508, 528)), .arrondi((455, 580), (480, 598), (520, 598), (545, 580)),
                       .trait((300, 345), (270, 260), (225, 270), (285, 190), (255, 150), (335, 140), (345, 75), (420, 105), (470, 45), (520, 95), (600, 55), (620, 115), (705, 105), (695, 165), (765, 200), (720, 240), (760, 300), (700, 345)),
                       .trait((300, 345), (345, 250), (365, 310), (430, 215), (445, 300), (510, 210), (530, 300), (590, 220), (625, 310), (655, 250), (700, 345)))

    static let oeil: [Trace] = {
        let c = CGPoint(x: 500, y: 390)
        var t = Trace.traits(.souple((190, 420), (300, 300), (470, 245), (640, 275), (800, 400)), .souple((190, 420), (330, 490), (500, 520), (670, 485), (800, 400)),
                             .souple((225, 330), (330, 235), (480, 190), (650, 215), (775, 310)), .arrondi((190, 420), (170, 415), (160, 425), (165, 440)))
        t += Trace.traits(arc(500, 385, 128, 128, -0.13, 0.63))
        t += Trace.gris(0.85, .rond(500, 385, 52, 52)) + [Trace(forme: .rond(470, 350, 20, 20), encre: .papier)] + Trace.traits(.rond(470, 350, 20, 20))
        for i in 0..<36 {
            let a: CGFloat = CGFloat(i) / 36 * 2 * CGFloat.pi
            let p = CGPoint(x: c.x + 118 * cos(a), y: 385 + 118 * sin(a))
            guard p.y > 278 else { continue }
            t.append(Trace(forme: .ligne([CGPoint(x: c.x + 64 * cos(a), y: 385 + 64 * sin(a)), p]), encre: .hachure))
        }
        let cils = Forme.souple((190, 420), (300, 300), (470, 245), (640, 275), (800, 400)).points
        for i in stride(from: 8, to: cils.count - 2, by: 3) {
            let p = cils[i], ecart: CGFloat = (p.x - 480) * 0.16
            t += Trace.traits(.arrondi((p.x, p.y), (p.x + ecart * 0.3, p.y - 18), (p.x + ecart * 0.7, p.y - 34), (p.x + ecart, p.y - 44)))
        }
        for x: CGFloat in stride(from: 230, through: 740, by: 22) {
            let y: CGFloat = 150 - 60 * sin((x - 200) / 600 * CGFloat.pi)
            t += Trace.traits(.arrondi((x, y + 30), (x + 8, y + 15), (x + 25, y - 5), (x + 48, y - 10)))
        }
        return t
    }()

    static let bouche: [Trace] = {
        let haut = Forme.souple((200, 375), (330, 310), (450, 255), (500, 275), (550, 255), (670, 310), (800, 375))
        let milieu = Forme.souple((200, 375), (340, 368), (450, 360), (500, 378), (550, 360), (660, 368), (800, 375))
        let bas = Forme.souple((200, 375), (330, 470), (430, 515), (500, 522), (570, 515), (670, 470), (800, 375))
        let dansHaut = zone(haut, milieu), dansBas = zone(milieu, bas)
        return Trace.traits(haut, milieu, bas, .arrondi((445, 100), (450, 150), (462, 200), (470, 235)), .arrondi((555, 100), (550, 150), (538, 200), (530, 235)), .arrondi((410, 590), (460, 612), (540, 612), (590, 590)))
            + Trace.hachures(angle: 1.4, pas: 13) { dansHaut($0) }
            + Trace.hachures(angle: 1.7, pas: 20) { dansBas($0) && (abs($0.x - 470) > 95 || $0.y > 490) }
    }()

    /// Zone comprise entre deux lignes qui vont de gauche à droite.
    private static func zone(_ a: Forme, _ b: Forme) -> (CGPoint) -> Bool {
        let haut = a.points, bas = b.points
        func hauteur(_ x: CGFloat, _ ligne: [CGPoint]) -> CGFloat? {
            for (p, q) in zip(ligne, ligne.dropFirst()) where p.x <= x && x <= q.x && q.x > p.x {
                let part: CGFloat = (x - p.x) / (q.x - p.x)
                return p.y + (q.y - p.y) * part
            }
            return nil
        }
        return { p in
            guard let y0 = hauteur(p.x, haut), let y1 = hauteur(p.x, bas) else { return false }
            return p.y > y0 + 3 && p.y < y1 - 3
        }
    }

    static let profil: [Trace] = Trace.traits(
        .souple((420, 90), (345, 140), (318, 220), (318, 290), (332, 330), (300, 390), (268, 435), (285, 458), (322, 462), (318, 485), (296, 508), (312, 528), (300, 552), (322, 575), (318, 605), (345, 640), (410, 645), (520, 600)),
        .souple((420, 90), (560, 65), (700, 120), (765, 250), (740, 390), (690, 480), (680, 580), (700, 700)), .arrondi((455, 625), (465, 660), (460, 690), (445, 710)),
        .souple((350, 338), (385, 322), (420, 345)), .souple((352, 340), (375, 360), (420, 345)), .arrondi((364, 328), (356, 340), (358, 350), (368, 356)), .souple((340, 290), (380, 268), (435, 285)),
        .souple((296, 510), (330, 522), (362, 512)), .arrondi((318, 445), (335, 430), (345, 445), (335, 458)),
        .souple((575, 330), (610, 300), (645, 335), (625, 395), (590, 440), (572, 410), (585, 370), (575, 330)), .souple((597, 335), (620, 335), (612, 385), (595, 405)),
        .souple((345, 145), (460, 170), (540, 230), (555, 320), (575, 330)), .souple((590, 440), (640, 470), (690, 480)), .arrondi((420, 100), (560, 120), (660, 210), (690, 330)), .arrondi((390, 120), (520, 140), (620, 220), (650, 310)))

    // MARK: Nature

    static let soleil: [Trace] = (0..<12).flatMap { i -> [Trace] in
        let a: CGFloat = CGFloat(i) * CGFloat.pi / 6
        let long: CGFloat = i % 2 == 0 ? 310 : 260
        return Trace.traits(.trait((500 + 185 * cos(a), 375 + 185 * sin(a)), (500 + long * cos(a), 375 + long * sin(a))))
    } + Trace.traits(.rond(500, 375, 155, 155), .arrondi((420, 410), (450, 470), (550, 470), (580, 410))) + paire(.rond(445, 345, 12, 17))

    static let arcEnCiel: [Trace] = Trace.traits(arc(500, 560, 380, 400, 0.5, 1), arc(500, 560, 325, 340, 0.5, 1), arc(500, 560, 270, 280, 0.5, 1), arc(500, 560, 215, 220, 0.5, 1))
        + Trace.silhouette(.rond(130, 570, 60, 50), .rond(200, 535, 75, 65), .rond(275, 570, 65, 50)) + Trace.silhouette(.rond(725, 570, 65, 50), .rond(800, 535, 75, 65), .rond(870, 570, 60, 50))

    static let champignon: [Trace] = Trace.pleine(.souple((430, 400), (440, 520), (400, 640), (500, 665), (600, 640), (560, 520), (570, 400)))
        + Trace.pleine(.souple(ferme: true, (200, 390), (240, 230), (380, 120), (500, 100), (620, 120), (760, 230), (800, 390), (650, 430), (500, 440), (350, 430)))
        + Trace.traits(.rond(500, 215, 52, 45), .rond(340, 280, 40, 38), .rond(660, 280, 40, 38), .rond(450, 350, 30, 25), .rond(580, 355, 24, 20), .trait((250, 665), (750, 665)))

    static let sapin: [Trace] = Trace.traits(.rectangle(460, 610, 80, 80)) + Trace.pleine(.trait((500, 340), (730, 610), (270, 610), (500, 340))) + Trace.pleine(.trait((500, 210), (690, 450), (310, 450), (500, 210)))
        + Trace.pleine(.trait((500, 90), (640, 300), (360, 300), (500, 90))) + Trace.traits(etoile(500, 75, 48), .rond(450, 250, 15, 15), .rond(540, 270, 15, 15), .rond(420, 410, 17, 17), .rond(510, 370, 17, 17), .rond(590, 415, 17, 17), .rond(370, 560, 18, 18), .rond(480, 520, 18, 18), .rond(610, 565, 18, 18))

    private static func etoile(_ x: CGFloat, _ y: CGFloat, _ r: CGFloat) -> Forme {
        .ligne((0...10).map { (i: Int) -> CGPoint in
            let a: CGFloat = CGFloat(i) * CGFloat.pi / 5 - CGFloat.pi / 2
            let l: CGFloat = i % 2 == 0 ? r : r * 0.42
            return CGPoint(x: x + l * cos(a), y: y + l * sin(a))
        })
    }

    private static let cactusSansEpines: [Trace] = Trace.silhouette(.souple(ferme: true, (500, 80), (565, 130), (575, 300), (575, 560), (425, 560), (425, 300), (435, 130)),
                                                  .souple(ferme: true, (440, 440), (340, 435), (285, 380), (280, 270), (315, 235), (350, 270), (355, 345), (440, 365)),
                                                  .souple(ferme: true, (560, 380), (660, 375), (715, 320), (720, 220), (685, 185), (650, 220), (645, 285), (560, 305)))
        + Trace.pleine(.trait((370, 550), (630, 550), (595, 690), (405, 690), (370, 550))) + Trace.traits(.trait((375, 590), (620, 590)))
        + Trace.traits(.trait((470, 170), (470, 530)), .trait((530, 170), (530, 530)))

    static let cactus: [Trace] = {
        var t = cactusSansEpines
        for i in 0..<5 {
            let y: CGFloat = 170 + CGFloat(i) * 80
            t += Trace.traits(.trait((490, y), (510, y + 12)), .trait((510, y), (490, y + 12)))
        }
        return t + Trace.traits(.rond(500, 72, 14, 14), .rond(480, 60, 12, 12), .rond(520, 60, 12, 12), .rond(500, 46, 12, 12))
    }()

    static let tulipe: [Trace] = Trace.traits(.arrondi((500, 330), (490, 450), (510, 580), (500, 700)))
        + Trace.pleine(.souple(ferme: true, (500, 690), (400, 610), (330, 480), (310, 370), (400, 440), (470, 550)))
        + Trace.pleine(.souple(ferme: true, (505, 690), (590, 620), (680, 520), (720, 420), (620, 480), (540, 570)))
        + Trace.traits(.arrondi((335, 410), (380, 520), (430, 600), (490, 670)), .arrondi((695, 455), (640, 540), (580, 610), (512, 670)))
        + Trace.pleine(.souple(ferme: true, (400, 120), (385, 230), (420, 310), (500, 345), (580, 310), (615, 230), (600, 120), (545, 180), (500, 90), (455, 180)))
        + Trace.traits(.arrondi((455, 180), (420, 230), (430, 300), (490, 342)), .arrondi((545, 180), (580, 230), (570, 300), (510, 342)))

    static let volcan: [Trace] = Trace.traits(.souple((120, 640), (260, 540), (350, 380), (420, 230)), .souple((580, 230), (650, 380), (740, 540), (880, 640)), .trait((80, 640), (920, 640)), .rond(500, 230, 80, 18),
                       .souple((440, 240), (450, 330), (430, 400), (460, 470), (490, 420), (505, 340), (530, 420), (545, 520), (575, 470), (560, 380), (555, 243)),
                       .arrondi((470, 215), (440, 150), (380, 130), (340, 170)), .arrondi((500, 215), (500, 140), (490, 100), (500, 60)), .arrondi((530, 215), (560, 150), (620, 130), (660, 170)),
                       .rond(320, 200, 13, 13), .rond(410, 85, 14, 14), .rond(600, 80, 14, 14), .rond(690, 205, 13, 13))

    static let ile: [Trace] = {
        var t = Trace.traits(.trait((60, 470), (940, 470)), .rond(220, 170, 60, 60))
        t += Trace.pleine(.souple(ferme: true, (230, 560), (350, 505), (520, 480), (690, 505), (800, 560), (660, 590), (400, 592)))
        t += Trace.pleine(.souple((505, 510), (520, 400), (560, 290), (610, 205), (640, 215), (595, 300), (560, 410), (555, 510)))
        for i in 0..<6 { // anneaux du tronc
            let y: CGFloat = 470 - CGFloat(i) * 42, x: CGFloat = 532 + CGFloat(i * i) * 2.6 + CGFloat(i) * 2
            t += Trace.traits(.arrondi((x - 20, y), (x - 8, y + 9), (x + 8, y + 9), (x + 22, y)))
        }
        let palmes: [Forme] = [.souple(ferme: true, (625, 205), (530, 140), (430, 150), (370, 220), (450, 195), (540, 195)), .souple(ferme: true, (625, 205), (590, 110), (500, 60), (420, 75), (510, 110), (570, 160)),
                               .souple(ferme: true, (625, 205), (660, 100), (750, 60), (830, 90), (740, 115), (680, 165)), .souple(ferme: true, (625, 205), (720, 140), (820, 160), (880, 240), (790, 205), (700, 200)),
                               .souple(ferme: true, (625, 205), (720, 230), (770, 300), (770, 370), (710, 310), (660, 250)), .souple(ferme: true, (625, 205), (540, 230), (490, 300), (485, 370), (540, 310), (595, 250))]
        for p in palmes { t += Trace.pleine(p) }
        return t + Trace.pleine(.rond(600, 232, 20, 20)) + Trace.pleine(.rond(642, 236, 20, 20))
            + Trace.traits(.vague(110, 640, longueur: 300, hauteur: 10, bosses: 3), .vague(560, 660, longueur: 330, hauteur: 10, bosses: 3))
    }()

    static let feuille: [Trace] = {
        let axe = Forme.arrondi((500, 70), (485, 250), (515, 430), (500, 700)).points
        var t = Trace.traits(.souple((500, 70), (400, 170), (320, 310), (340, 450), (420, 550), (503, 590)), .souple((500, 70), (600, 170), (685, 310), (665, 450), (585, 550), (503, 590)), .ligne(axe))
        for i in 0..<6 {
            let y: CGFloat = 190 + CGFloat(i) * 66
            let demi: CGFloat = [105, 140, 155, 145, 110, 65][i]
            t += Trace.traits(.arrondi((500, y), (500 - demi * 0.5, y - 12), (500 - demi * 0.8, y - 32), (500 - demi, y - 55)), .arrondi((500, y + 14), (500 + demi * 0.5, y + 2), (500 + demi * 0.8, y - 18), (500 + demi, y - 41)))
        }
        return t
    }()

    // MARK: Objets et lieux

    static let glace: [Trace] = Trace.pleine(.trait((360, 370), (640, 370), (500, 700), (360, 370)))
        + Trace.traits(.trait((420, 370), (557, 565)), .trait((500, 370), (585, 498)), .trait((580, 370), (443, 565)), .trait((500, 370), (415, 498)))
        + Trace.pleine(.rond(425, 285, 105, 100)) + Trace.pleine(.rond(575, 285, 105, 100)) + Trace.pleine(.rond(500, 175, 105, 100))
        + Trace.pleine(.rond(500, 62, 26, 26)) + Trace.traits(.arrondi((505, 38), (515, 22), (530, 14), (550, 12)))

    static let bateau: [Trace] = Trace.traits(.trait((220, 500), (780, 500), (690, 620), (310, 620), (220, 500)), .trait((490, 500), (490, 100)), .trait((475, 460), (475, 140), (260, 460), (475, 460)), .trait((510, 460), (510, 180), (700, 460), (510, 460)),
                       .trait((490, 100), (560, 75), (490, 55), (490, 100)), .rond(400, 555, 18, 18), .rond(500, 555, 18, 18), .rond(600, 555, 18, 18), .vague(110, 660, longueur: 780, hauteur: 18, bosses: 6))

    static let voiture: [Trace] = Trace.traits(.souple((130, 510), (120, 430), (160, 390), (300, 365), (390, 260), (480, 235), (610, 240), (710, 300), (760, 370), (860, 400), (885, 460), (870, 510)), .trait((130, 510), (870, 510)),
                       .trait((345, 365), (415, 285), (520, 270), (520, 365), (345, 365)), .trait((550, 365), (550, 270), (620, 280), (705, 365), (550, 365)), .trait((555, 415), (600, 415)), .rond(850, 440, 16, 20))
        + Trace.pleine(.rond(290, 510, 82, 82)) + Trace.pleine(.rond(715, 510, 82, 82)) + Trace.traits(.rond(290, 510, 38, 38), .rond(715, 510, 38, 38))

    static let fusee: [Trace] = Trace.pleine(.trait((390, 420), (290, 540), (290, 610), (400, 560))) + Trace.pleine(.trait((610, 420), (710, 540), (710, 610), (600, 560)))
        + Trace.pleine(.souple(ferme: true, (500, 60), (580, 170), (620, 320), (610, 480), (580, 580), (420, 580), (390, 480), (380, 320), (420, 170)))
        + Trace.traits(.arrondi((418, 175), (460, 195), (540, 195), (582, 175)), .rond(500, 290, 55, 55), .rond(500, 290, 38, 38), .rond(500, 430, 32, 32), .trait((430, 580), (445, 610), (555, 610), (570, 580)),
                       .souple((450, 612), (420, 660), (455, 650), (465, 720), (500, 670), (535, 720), (545, 650), (580, 660), (550, 612)), etoile(180, 190, 34), etoile(820, 270, 42), etoile(200, 440, 24), etoile(780, 100, 24))

    private static let gateauSansBougies: [Trace] = Trace.traits(.trait((250, 420), (250, 610)), .trait((750, 420), (750, 610)), arc(500, 610, 250, 50, 0, 0.5), arc(500, 630, 330, 65, -0.03, 0.53),
                       .souple((250, 420), (270, 480), (310, 490), (340, 450), (380, 510), (430, 520), (460, 465), (510, 480), (550, 530), (600, 510), (640, 460), (690, 490), (735, 470), (750, 420)))
        + Trace.traits(.rond(500, 420, 250, 52))

    static let gateau: [Trace] = {
        var t = gateauSansBougies
        let bougies: [CGFloat] = [390, 500, 610]
        for x in bougies {
            t += Trace.pleine(.rectangle(x - 13, 280, 26, 135))
            t += Trace.traits(.trait((x, 280), (x, 262)), .souple(ferme: true, (x, 205), (x + 17, 240), (x, 264), (x - 17, 240)))
            t += Trace.traits(.trait((x - 13, 330), (x + 13, 312)), .trait((x - 13, 375), (x + 13, 357)))
        }
        return t
    }()

    static let chateau: [Trace] = {
        func creneaux(_ x: CGFloat, _ y: CGFloat, _ largeur: CGFloat, _ n: Int) -> Forme {
            let pas: CGFloat = largeur / CGFloat(2 * n - 1)
            var p: [CGPoint] = []
            for i in 0..<(2 * n - 1) {
                let haut: CGFloat = i % 2 == 0 ? y - 32 : y
                p.append(CGPoint(x: x + CGFloat(i) * pas, y: haut))
                p.append(CGPoint(x: x + CGFloat(i + 1) * pas, y: haut))
            }
            return .ligne(p)
        }
        return Trace.traits(creneaux(330, 370, 340, 6), .trait((330, 338), (330, 640)), .trait((670, 338), (670, 640)), .ligne(arc(500, 520, 65, 75, 0.5, 1).points), .trait((435, 520), (435, 640)), .trait((565, 520), (565, 640)), .trait((130, 640), (870, 640)),
                            .trait((500, 445), (500, 640)))
            + paire(.trait((190, 640), (190, 270)), .trait((330, 640), (330, 270)), .trait((165, 270), (355, 270), (260, 120), (165, 270)), .trait((260, 120), (260, 60), (315, 80), (260, 98)), arc(260, 370, 22, 26, 0.5, 1), .trait((238, 370), (238, 415), (282, 415), (282, 370)))
    }()

    static let train: [Trace] = Trace.traits(.rectangle(150, 200, 210, 300), .rectangle(190, 240, 130, 110), .rectangle(130, 170, 250, 30), .trait((360, 330), (740, 330)), .arrondi((740, 330), (810, 340), (810, 490), (740, 500)), .trait((740, 500), (360, 500)), .trait((740, 330), (740, 500)),
                       .trait((620, 330), (610, 220), (590, 190), (710, 190), (690, 220), (680, 330)), .arrondi((440, 330), (440, 260), (520, 260), (520, 330)), .trait((770, 500), (880, 580), (750, 580)), 
                       .trait((100, 625), (920, 625)), .rond(740, 130, 32, 26), .rond(810, 95, 42, 32), .rond(890, 60, 40, 30))
        + Trace.pleine(.rond(255, 535, 88, 88)) + Trace.pleine(.rond(480, 565, 58, 58)) + Trace.pleine(.rond(650, 565, 58, 58)) + Trace.traits(.rond(255, 535, 25, 25), .rond(480, 565, 18, 18), .rond(650, 565, 18, 18), .trait((255, 560), (650, 583)))

    static let phare: [Trace] = Trace.traits(.trait((60, 560), (300, 560)), .trait((760, 560), (940, 560))) + Trace.pleine(.souple((240, 650), (300, 570), (420, 545), (560, 540), (700, 560), (790, 650)))
        + Trace.pleine(.trait((445, 230), (555, 230), (600, 565), (400, 565), (445, 230))) + Trace.traits(.trait((436, 300), (565, 300)), .trait((424, 385), (576, 385)), .trait((413, 470), (588, 470)), .rectangle(425, 212, 150, 18), .rectangle(455, 130, 90, 82), .trait((500, 130), (500, 212)),
                       arc(500, 130, 62, 48, 0.5, 1), .trait((438, 130), (562, 130)), .trait((500, 82), (500, 50)), .trait((440, 150), (150, 80)), .trait((440, 190), (150, 230)), .trait((560, 150), (850, 80)), .trait((560, 190), (850, 230)),
                       .ligne(arc(500, 535, 24, 30, 0.5, 1).points), .trait((476, 535), (476, 565)), .trait((524, 535), (524, 565)), .vague(100, 690, longueur: 800, hauteur: 12, bosses: 7))

    static let velo: [Trace] = Trace.traits(.rond(270, 490, 160, 160), .rond(270, 490, 145, 145), .rond(730, 490, 160, 160), .rond(730, 490, 145, 145), .rond(480, 490, 38, 38), .rond(270, 490, 14, 14), .rond(730, 490, 14, 14),
                       .trait((270, 490), (400, 265), (480, 490), (270, 490)), .trait((480, 490), (670, 285), (400, 285)), .trait((730, 490), (650, 220)), .arrondi((650, 220), (690, 190), (740, 200), (735, 250)), .trait((400, 285), (385, 225)), .souple(ferme: true, (320, 205), (380, 210), (445, 212), (385, 235), (335, 235)),
                       .trait((480, 490), (520, 560)), .trait((495, 563), (548, 557)), .trait((270, 475), (480, 452)), .trait((270, 505), (480, 528)))

    static let livre: [Trace] = Trace.traits(.souple((500, 260), (420, 215), (300, 205), (160, 245)), .trait((160, 245), (110, 540)), .souple((110, 540), (270, 495), (400, 505), (500, 560)), .trait((500, 260), (500, 560)),
                       .souple((110, 540), (112, 562), (118, 575)), .souple((118, 575), (280, 528), (400, 538), (500, 592)), .trait((500, 560), (500, 592)))
        + Trace.traits(Forme.souple((500, 260), (420, 215), (300, 205), (160, 245)).miroir, .trait((840, 245), (890, 540)), Forme.souple((110, 540), (270, 495), (400, 505), (500, 560)).miroir, Forme.souple((110, 540), (112, 562), (118, 575)).miroir, Forme.souple((118, 575), (280, 528), (400, 538), (500, 592)).miroir)
        + (0..<6).flatMap { i -> [Trace] in
            let y: CGFloat = 295 + CGFloat(i) * 36, k: CGFloat = CGFloat(i) * 6
            let ligne = Forme.souple((195 - k, y - 5), (310 - k * 0.6, y - 38), (400, y - 28), (470, y + 5))
            return [Trace(forme: ligne, encre: .hachure), Trace(forme: ligne.miroir, encre: .hachure)]
        }

    static let natureMorte: [Trace] = {
        func deplacer(_ t: [Trace], _ dx: CGFloat, _ dy: CGFloat, _ k: CGFloat) -> [Trace] {
            t.map { trace in Trace(forme: .ligne(trace.forme.points.map { CGPoint(x: $0.x * k + dx, y: $0.y * k + dy) }), encre: trace.encre) }
        }
        func fruit(_ x: CGFloat, _ y: CGFloat, _ r: CGFloat) -> [Trace] {
            var t = Trace.gris(0.35, .rond(x + r * 0.55, y + r * 0.93, r * 1.15, r * 0.2)) + Trace.pleine(.rond(x, y, r, r * 0.95))
            for i in 0..<8 { t += Trace.gris(0.08, .ombreBoule(CGPoint(x: x, y: y), rayon: r * 0.95, angle: .pi / 4, bord: -0.2 + CGFloat(i) * 0.12)) }
            return t + Trace.traits(.arrondi((x - r * 0.3, y - r * 0.75), (x - r * 0.1, y - r * 0.6), (x + r * 0.1, y - r * 0.6), (x + r * 0.3, y - r * 0.75)), .arrondi((x, y - r * 0.65), (x + 2, y - r * 0.9), (x + 8, y - r * 1.1), (x + 18, y - r * 1.25)))
        }
        let silhouetteVase = Forme.souple(ferme: true, (430, 135), (452, 215), (395, 320), (345, 440), (375, 570), (435, 640), (500, 655), (565, 640), (625, 570), (655, 440), (605, 320), (548, 215), (570, 135))
        let ombre = Forme.souple(ferme: true, (560, 140), (540, 215), (590, 330), (600, 450), (570, 570), (520, 652), (565, 640), (625, 570), (655, 440), (605, 320), (548, 215), (570, 135))
        var t = Trace.traits(.trait((60, 480), (940, 480))) + Trace.gris(0.3, .rond(560, 612, 230, 32))
        t += deplacer([Trace(forme: silhouetteVase, encre: .papier)] + Dessins.vase + Trace.gris(0.3, ombre), -100, 20, 0.92)
        return t + fruit(610, 535, 82) + fruit(745, 580, 78)
    }()

    static let rue: [Trace] = {
        // Tout converge vers le point (500, 400).
        func p(_ x: CGFloat, _ y: CGFloat, _ k: CGFloat) -> (CGFloat, CGFloat) { (500 + (x - 500) * k, 400 + (y - 400) * k) }
        var t: [Trace] = []
        let reperes: [CGFloat] = [1, 0.62, 0.4, 0.26, 0.17]
        let sommets: [CGFloat] = [60, -60, 100, -20]
        for cote in 0..<2 {
            func trace(_ f: Forme) { t += Trace.traits(cote == 0 ? f : f.miroir) }
            for i in 0..<4 {
                let a = reperes[i], b = reperes[i + 1], h: CGFloat = max(60, sommets[(i + cote) % 4] + (i == 0 ? 60 : 0))
                trace(.trait(p(80, 640, a), p(80, h, a), p(80, h, b), p(80, 640, b), p(80, 640, a)))
                let m1: CGFloat = a - (a - b) * 0.3, m2: CGFloat = a - (a - b) * 0.65
                for y: CGFloat in [190, 360] { trace(.trait(p(80, y, m1), p(80, y, m2), p(80, y + 95, m2), p(80, y + 95, m1), p(80, y, m1))) }
                if i < 2 { trace(.trait(p(80, 640, m1), p(80, 510, m1), p(80, 510, m2), p(80, 640, m2))) }
            }
            trace(.trait(p(200, 640, 1.35), p(200, 640, 0.17)))
        }
        for k: CGFloat in [1.3, 0.8, 0.5, 0.32] { t += Trace.traits(.trait(p(500, 640, k), p(500, 640, k * 0.8))) }
        return t + Trace.traits(.trait(p(80, 400, 0.17), p(920, 400, 0.17)))
    }()
}
