import Foundation

extension Forme {
    /// La même forme de l'autre côté de l'axe vertical de la page.
    var miroir: Forme { .ligne(points.map { CGPoint(x: Page.taille.width - $0.x, y: $0.y) }) }

    /// Membre du corps : une ligne d'axe avec une demi-largeur à chaque articulation.
    static func membre(_ axe: (x: CGFloat, y: CGFloat, l: CGFloat)...) -> Forme {
        let gauche = axe.map { CGPoint(x: $0.x - $0.l, y: $0.y) }
        let droite = axe.map { CGPoint(x: $0.x + $0.l, y: $0.y) }
        return .ligne(gauche + droite.reversed() + [gauche[0]])
    }
}

extension Dessins {

    // MARK: Petits

    static func petitPoisson(_ x: CGFloat, _ y: CGFloat, taille k: CGFloat) -> [Trace] {
        let queue = Forme.trait((x + 95 * k, y), (x + 180 * k, y - 60 * k), (x + 180 * k, y + 60 * k), (x + 95 * k, y))
        return Trace.traits(.rond(x, y, 100 * k, 65 * k), queue, .rond(x - 50 * k, y - 15 * k, 9 * k, 9 * k),
                            .arrondi((x - 88 * k, y + 22 * k), (x - 75 * k, y + 36 * k),
                                     (x - 58 * k, y + 36 * k), (x - 46 * k, y + 24 * k)))
    }

    static let chenille: [Trace] = {
        let anneaux: [(CGFloat, CGFloat, CGFloat)] = [(860, 440, 45), (780, 425, 55), (680, 420, 65), (560, 425, 75), (425, 420, 85)]
        var t: [Trace] = []
        for (x, y, r) in anneaux {
            t += Trace.traits(.trait((x - 12, y + r - 4), (x - 18, y + r + 40)), .trait((x + 12, y + r - 4), (x + 18, y + r + 40)))
            t += Trace.pleine(.rond(x, y, r, r))
        }
        return t + Trace.pleine(.rond(250, 350, 125, 125))
            + Trace.traits(.rond(205, 325, 12, 16), .rond(290, 325, 12, 16),
                           .arrondi((195, 385), (220, 430), (280, 430), (305, 385)),
                           .arrondi((210, 232), (200, 170), (175, 140), (150, 135)), .rond(138, 135, 13, 13),
                           .arrondi((290, 232), (300, 170), (325, 140), (350, 135)), .rond(362, 135, 13, 13))
    }()

    // MARK: Enfants

    enum Matiere: CaseIterable { case poils, plumes, ecailles }

    /// Une matière dessinée dans un carré de 230 de côté.
    static func matiere(_ m: Matiere, _ x0: CGFloat, _ y0: CGFloat) -> [Trace] {
        var t = Trace.traits(.rectangle(x0, y0, 230, 230))
        switch m {
        case .poils:
            for rang in 0..<5 {
                for i in 0..<7 {
                    let x: CGFloat = x0 + 22 + CGFloat(i) * 29 + (rang % 2 == 0 ? 0 : 10)
                    let y: CGFloat = y0 + 14 + CGFloat(rang) * 42
                    t += Trace.traits(.arrondi((x, y), (x + 2, y + 14), (x + 4, y + 24), (x - 8, y + 34)))
                }
            }
        case .plumes:
            for rang in 0..<3 {
                for i in 0..<(rang % 2 == 0 ? 3 : 2) {
                    let x: CGFloat = x0 + 45 + CGFloat(i) * 70 + (rang % 2 == 0 ? 0 : 35)
                    let y: CGFloat = y0 + 14 + CGFloat(rang) * 62
                    t += Trace.traits(.arrondi((x - 26, y), (x - 26, y + 98), (x + 26, y + 98), (x + 26, y)),
                                      .trait((x, y + 5), (x, y + 60)))
                }
            }
        case .ecailles:
            for rang in 0..<5 {
                for i in 0..<(rang % 2 == 0 ? 5 : 4) {
                    let x: CGFloat = x0 + 15 + CGFloat(i) * 40 + (rang % 2 == 0 ? 0 : 20)
                    let y: CGFloat = y0 + 14 + CGFloat(rang) * 40
                    t += Trace.traits(.arrondi((x, y), (x + 2, y + 44), (x + 38, y + 44), (x + 40, y)))
                }
            }
        }
        return t
    }

    static let herisson: [Trace] = {
        var t = Trace.traits(
            .arrondi((345, 330), (270, 390), (230, 440), (180, 465)),
            .arrondi((180, 495), (240, 545), (300, 560), (380, 560)),
            .rond(176, 480, 17, 15), .rond(290, 425, 10, 13),
            .arrondi((235, 505), (250, 520), (270, 520), (285, 508)),
            .rond(332, 402, 20, 24),
            .trait((380, 560), (780, 560)),
            .arrondi((400, 560), (395, 600), (455, 600), (455, 562)), .arrondi((670, 560), (665, 600), (725, 600), (725, 562)))
        // Piquants en rangées, tous orientés vers l'extérieur et vers l'arrière.
        for rang in 0..<4 {
            let k: CGFloat = 1 - CGFloat(rang) * 0.23
            for i in 0...(13 - rang * 2) {
                let part: CGFloat = CGFloat(i) / CGFloat(13 - rang * 2)
                let a: CGFloat = CGFloat.pi * (1.13 + part * 0.82)
                let x: CGFloat = 570 + 215 * k * cos(a)
                let y: CGFloat = 550 + 270 * k * sin(a)
                t += Trace.traits(.trait((x - 9, y + 5), (x + 48 * cos(a) + 16, y + 48 * sin(a)), (x + 9, y - 3)))
            }
        }
        return t
    }()

    static let aileHaute = Forme.souple(ferme: true, (478, 330), (400, 220), (290, 140), (180, 150), (150, 260), (210, 370), (340, 410), (478, 380))
    static let aileBasse = Forme.souple(ferme: true, (478, 400), (370, 430), (270, 480), (260, 580), (340, 640), (430, 590), (480, 470))

    // MARK: Grands

    static let chienOvales = Trace.accents(.rond(600, 345, 115, 92), .rond(365, 340, 80, 74), .rond(765, 205, 66, 60),
                                           .trait((365, 268), (600, 253), (765, 205)))

    static func chien(pattesPliees: Bool = true) -> [Trace] {
        let corps = Forme.souple(ferme: true, (300, 300), (365, 266), (480, 272), (590, 250), (680, 275), (715, 345),
                                 (670, 420), (580, 438), (460, 408), (370, 414), (300, 385))
        let cou = Forme.trait((590, 262), (712, 170), (800, 262), (710, 360), (590, 262))
        let tete = Forme.rond(765, 205, 66, 60)
        let museau = Forme.souple(ferme: true, (795, 185), (865, 200), (885, 222), (870, 248), (800, 255))
        let arriere: Forme, arriereLoin: Forme, avant: Forme, avantLoin: Forme
        if pattesPliees {
            arriere = .membre((365, 350, 58), (385, 455, 34), (325, 535, 17), (345, 640, 15))
            arriereLoin = .membre((340, 380, 40), (330, 460, 28), (262, 530, 15), (255, 635, 14))
            avant = .membre((640, 370, 42), (632, 480, 23), (640, 555, 17), (630, 640, 15))
            avantLoin = .membre((670, 380, 30), (705, 470, 20), (728, 545, 15), (755, 625, 13))
        } else {
            arriere = .membre((350, 390, 18), (350, 640, 18))
            arriereLoin = .membre((420, 390, 18), (420, 640, 18))
            avant = .membre((600, 390, 18), (600, 640, 18))
            avantLoin = .membre((670, 390, 18), (670, 640, 18))
        }
        var t = Trace.pleine(arriereLoin) + Trace.pleine(avantLoin)
        t += Trace.traits(.arrondi((305, 295), (230, 280), (185, 215), (190, 150)), .arrondi((300, 322), (205, 310), (165, 230), (190, 150)))
        t += Trace.silhouette(corps, cou, tete, museau, arriere, avant)
        t += Trace.traits(.rond(790, 192, 8, 9), .rond(878, 212, 13, 11), .arrondi((820, 245), (840, 248), (855, 245), (868, 238)))
        return t + Trace.pleine(.souple(ferme: true, (722, 160), (700, 195), (698, 260), (725, 280), (752, 235), (755, 170)))
    }

    // MARK: Ados et adultes

    static func paysageCadre(tiers: Bool, reperes: Bool = false) -> [Trace] {
        let horizon: CGFloat = tiers ? 460 : 372, x: CGFloat = tiers ? 617 : 500
        var t = Trace.traits(.rectangle(150, 110, 700, 525), .trait((150, horizon), (850, horizon)))
        t += arbre(x, sol: horizon + 22, taille: 0.75)
        if reperes {
            t += Trace.accents(.trait((383, 110), (383, 635)), .trait((617, 110), (617, 635)),
                               .trait((150, 285), (850, 285)), .trait((150, 460), (850, 460)))
        }
        return t
    }

    static let cretes: [(Forme, CGFloat)] = [
        (.trait((150, 330), (260, 220), (340, 270), (450, 160), (580, 280), (690, 200), (850, 320), (850, 635), (150, 635), (150, 330)), 0.12),
        (.trait((150, 400), (300, 330), (420, 400), (560, 340), (720, 420), (850, 370), (850, 635), (150, 635), (150, 400)), 0.34),
        (.trait((150, 520), (320, 470), (520, 530), (700, 480), (850, 530), (850, 635), (150, 635), (150, 520)), 0.72)
    ]

    static let plansDeValeur: [Trace] = cretes.flatMap { crete in
        [Trace(forme: crete.0, encre: .papier)] + Trace.gris(crete.1, crete.0)
    } + Trace.traits(.rectangle(150, 110, 700, 525))

    static let paysageCompose: [Trace] = {
        var t = Trace.traits(.rond(383, 245, 38, 38))
        let montagnes = Forme.trait((150, 460), (150, 390), (270, 310), (350, 360), (470, 290), (640, 400), (740, 350), (850, 420), (850, 460), (150, 460))
        let butte = Forme.arrondi((150, 560), (350, 470), (600, 480), (850, 540))
        let coins = [CGPoint(x: 850, y: 635), CGPoint(x: 150, y: 635)]
        t += Trace.pleine(montagnes) + Trace.gris(0.12, montagnes)
        t += Trace.gris(0.28, .rectangle(150, 460, 700, 175))
        t += Trace.gris(0.4, .ligne(butte.points + coins)) + Trace.traits(butte)
        let sujet = arbre(640, sol: 540, taille: 1.0)
        t += sujet
        t += sujet.filter { $0.encre == .papier }.flatMap { Trace.gris(0.72, $0.forme) }
        return t + Trace.traits(.rectangle(150, 110, 700, 525))
    }()
}
