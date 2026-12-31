import Foundation

/// Les sujets dessinés, réutilisés par les cours.
enum Dessins {

    // MARK: Personnages

    static func bonhomme(bras: Bool = true) -> [Trace] {
        var t = Trace.traits(.rond(500, 170, 95, 95), .rond(465, 155, 7, 10), .rond(535, 155, 7, 10),
                             .arrondi((455, 195), (475, 228), (525, 228), (545, 195)),
                             .rond(500, 395, 95, 130),
                             .trait((460, 513), (440, 670), (395, 675)), .trait((540, 513), (560, 670), (605, 675)))
        if bras { t += Trace.traits(.trait((417, 330), (290, 420)), .trait((583, 330), (710, 420))) }
        return t
    }

    enum Emotion { case joie, colere, surprise, tristesse }

    static func emotion(_ e: Emotion) -> [Trace] {
        let tete = Trace.traits(.rond(500, 375, 240, 270))
        let yeux = Trace.traits(.rond(410, 330, 18, 26), .rond(590, 330, 18, 26))
        switch e {
        case .joie:
            return tete + yeux + Trace.accents(
                .arrondi((360, 265), (385, 230), (435, 230), (460, 260)),
                .arrondi((540, 260), (565, 230), (615, 230), (640, 265)),
                .arrondi((385, 465), (430, 565), (570, 565), (615, 465)))
        case .colere:
            return tete + yeux + Trace.accents(
                .trait((355, 245), (465, 290)), .trait((645, 245), (535, 290)),
                .arrondi((410, 530), (450, 475), (550, 475), (590, 530)))
        case .surprise:
            return tete + Trace.traits(.rond(410, 330, 32, 42), .rond(590, 330, 32, 42),
                                       .rond(410, 335, 9, 12), .rond(590, 335, 9, 12))
                + Trace.accents(.arrondi((360, 240), (385, 195), (435, 195), (460, 240)),
                                .arrondi((540, 240), (565, 195), (615, 195), (640, 240)),
                                .rond(500, 510, 42, 58))
        case .tristesse:
            return tete + yeux + Trace.accents(
                .trait((360, 290), (455, 250)), .trait((640, 290), (545, 250)),
                .arrondi((420, 535), (455, 490), (545, 490), (580, 535)))
        }
    }

    /// Visage de face. `yeux` est la hauteur de la ligne des yeux, 375 étant la bonne.
    static func visage(yeux y: CGFloat = 375, reperes: Bool = false) -> [Trace] {
        let bas: CGFloat = 645
        let nez = y + (bas - y) / 2, bouche = nez + (bas - nez) / 3
        var t = Trace.traits(
            .souple(ferme: true, (500, 105), (640, 160), (698, 320), (680, 470), (600, 605), (500, 645),
                    (400, 605), (320, 470), (302, 320), (360, 160)),
            .arrondi((380, y), (400, y - 28), (440, y - 28), (460, y)),
            .arrondi((380, y), (400, y + 22), (440, y + 22), (460, y)),
            .arrondi((540, y), (560, y - 28), (600, y - 28), (620, y)),
            .arrondi((540, y), (560, y + 22), (600, y + 22), (620, y)),
            .rond(420, y - 2, 14, 16), .rond(580, y - 2, 14, 16),
            .arrondi((370, y - 48), (400, y - 70), (440, y - 68), (465, y - 52)),
            .arrondi((535, y - 52), (560, y - 68), (600, y - 70), (630, y - 48)),
            .arrondi((468, nez - 8), (485, nez + 12), (515, nez + 12), (532, nez - 8)),
            .arrondi((435, bouche), (470, bouche - 10), (530, bouche - 10), (565, bouche)),
            .arrondi((435, bouche), (470, bouche + 26), (530, bouche + 26), (565, bouche)),
            .arrondi((303, y - 15), (260, y - 40), (262, nez), (318, nez)),
            .arrondi((697, y - 15), (740, y - 40), (738, nez), (682, nez)))
        if reperes {
            t += Trace.accents(.trait((230, y), (770, y)), .trait((270, nez), (730, nez)),
                               .trait((330, bouche), (670, bouche)), .trait((500, 80), (500, 670)))
        }
        return t
    }

    static func coureur(mouvement: Bool, action: Bool = false) -> [Trace] {
        var t: [Trace]
        if mouvement {
            t = Trace.traits(.rond(615, 150, 52, 58), .rond(550, 290, 58, 82), .rond(485, 420, 52, 42),
                             .trait((575, 235), (665, 325), (755, 265)), .trait((530, 245), (425, 290), (385, 390)),
                             .trait((510, 445), (640, 490), (610, 635), (665, 645)),
                             .trait((465, 450), (385, 555), (240, 530), (225, 575)))
            if action { t += Trace.accents(.arrondi((650, 90), (590, 260), (520, 440), (235, 545))) }
        } else {
            t = Trace.traits(.rond(500, 130, 52, 58), .rond(500, 275, 60, 85), .rond(500, 405, 55, 40),
                             .trait((445, 235), (415, 335), (420, 430)), .trait((555, 235), (585, 335), (580, 430)),
                             .trait((475, 440), (470, 550), (470, 665), (430, 670)),
                             .trait((525, 440), (530, 550), (530, 665), (570, 670)))
            if action { t += Trace.accents(.trait((500, 60), (500, 690))) }
        }
        return t
    }

    // MARK: Animaux

    private static let corpsOiseau = Forme.rond(470, 410, 185, 120)
    private static let teteOiseau = Forme.rond(660, 285, 88, 85)
    private static let bec = Forme.trait((735, 255), (835, 292), (738, 322), (735, 255))
    private static let queueOiseau = Forme.trait((320, 370), (165, 300), (175, 430), (315, 440), (320, 370))

    static let oiseauFormes = Trace.accents(corpsOiseau, teteOiseau, bec, queueOiseau)
    static let oiseau = Trace.silhouette(queueOiseau, bec, corpsOiseau, teteOiseau)
        + Trace.traits(.rond(690, 265, 9, 11), .trait((735, 255), (835, 292), (738, 322)),
                       .arrondi((380, 360), (400, 500), (530, 510), (585, 385)),
                       .trait((445, 530), (435, 640), (395, 660)), .trait((435, 640), (475, 660)),
                       .trait((520, 526), (525, 640), (485, 660)), .trait((525, 640), (565, 660)))

    // MARK: Nature et lieux

    static func arbre(_ x: CGFloat, sol y: CGFloat, taille k: CGFloat) -> [Trace] {
        let tronc = Forme.trait((x - 18 * k, y), (x - 14 * k, y - 170 * k), (x + 14 * k, y - 170 * k), (x + 18 * k, y))
        let feuilles = Forme.souple(ferme: true,
            (x - 60 * k, y - 140 * k), (x - 115 * k, y - 190 * k), (x - 90 * k, y - 260 * k),
            (x - 40 * k, y - 330 * k), (x + 40 * k, y - 335 * k), (x + 95 * k, y - 265 * k),
            (x + 115 * k, y - 190 * k), (x + 55 * k, y - 140 * k))
        return Trace.pleine(tronc) + Trace.pleine(feuilles)
    }

    static let maison = Trace.traits(
        .rectangle(350, 340, 300, 310), .trait((310, 340), (500, 160), (690, 340), (310, 340)),
        .rectangle(460, 500, 80, 150), .rectangle(385, 390, 70, 70), .rectangle(545, 390, 70, 70),
        .rond(850, 140, 60, 60))

    static let nuagePluieMer = Trace.traits(
        .souple(ferme: true, (300, 270), (230, 210), (310, 140), (400, 150), (490, 90), (590, 140),
                (690, 150), (750, 220), (690, 275), (500, 285)),
        .trait((330, 330), (310, 430)), .trait((430, 330), (410, 430)), .trait((530, 330), (510, 430)),
        .trait((630, 330), (610, 430)),
        .vague(100, 540, longueur: 800, hauteur: 28, bosses: 5),
        .vague(100, 630, longueur: 800, hauteur: 28, bosses: 5))

    static func route(juste: Bool = true, reperes: Bool = false) -> [Trace] {
        let fuite: (CGFloat, CGFloat) = (500, 300)
        var t = Trace.traits(.trait((40, 300), (960, 300)))
        if juste {
            t += Trace.traits(.trait((180, 720), fuite, (820, 720)))
            // Des poteaux de même hauteur réelle : de plus en plus petits et rapprochés.
            for k: CGFloat in [1, 0.6, 0.38, 0.25, 0.17] {
                let x = 500 + 420 * k
                t += Trace.traits(.trait((x, 300 + 330 * k), (x, 300 - 240 * k)))
            }
            for k: CGFloat in [0.9, 0.55, 0.33, 0.2] {
                t += Trace.traits(.trait((500, 300 + 420 * k), (500, 300 + 420 * k * 0.8)))
            }
        } else {
            t += Trace.traits(.trait((300, 720), (300, 300)), .trait((700, 720), (700, 300)))
            for x: CGFloat in [760, 810, 860, 910] { t += Trace.traits(.trait((x, 560), (x, 200))) }
        }
        if reperes {
            t += Trace.accents(.trait((920, 630), fuite, (920, 60)), .rond(500, 300, 12, 12))
        }
        return t
    }

    // MARK: Volumes et objets

    static func boule(lumiereAGauche: Bool, valeurs: Bool = true, hachuree: Bool = false) -> [Trace] {
        let c = CGPoint(x: 500, y: 330), r: CGFloat = 200
        let angle: CGFloat = lumiereAGauche ? .pi / 4 : 3 * .pi / 4
        let centreOmbre: CGFloat = lumiereAGauche ? 610 : 390
        let ombre = Forme.rond(centreOmbre, 535, 230, 36)
        var t: [Trace] = []
        if valeurs && !hachuree { t += Trace.gris(0.45, ombre) }
        if hachuree {
            t += Trace.hachures(angle: 0, pas: 9) { p in
                let u: CGFloat = (p.x - centreOmbre) / 230
                let v: CGFloat = (p.y - 535) / 36
                return u * u + v * v < 1
            }
        }
        t += Trace.pleine(.rond(c.x, c.y, r, r))
        if hachuree {
            let cosinus: CGFloat = cos(angle), sinus: CGFloat = sin(angle)
            func ombree(_ p: CGPoint, bord: CGFloat) -> Bool {
                let dx: CGFloat = (p.x - c.x) / r, dy: CGFloat = (p.y - c.y) / r
                let u: CGFloat = dx * cosinus + dy * sinus
                let v: CGFloat = dy * cosinus - dx * sinus
                guard u * u + v * v < 0.97 else { return false }
                let limite: CGFloat = bord * max(0, 1 - v * v).squareRoot()
                return u > limite
            }
            t += Trace.hachures(angle: angle + .pi / 2, pas: 15) { ombree($0, bord: 0) }
            t += Trace.hachures(angle: angle + .pi / 3, pas: 15) { ombree($0, bord: 0.4) }
        } else if valeurs {
            for i in 0..<12 {
                let bord = -0.4 + CGFloat(i) * 0.09
                t += Trace.gris(0.075, .ombreBoule(c, rayon: r, angle: angle, bord: bord))
            }
        }
        return t
    }

    static func cube(_ dessus: CGFloat, _ gauche: CGFloat, _ droite: CGFloat, ombre: Bool = true) -> [Trace] {
        let haut = Forme.trait((500, 150), (690, 235), (500, 330), (310, 235), (500, 150))
        let g = Forme.trait((310, 235), (500, 330), (500, 590), (310, 480), (310, 235))
        let d = Forme.trait((690, 235), (500, 330), (500, 590), (690, 480), (690, 235))
        var t: [Trace] = []
        if ombre { t += Trace.gris(0.3, .trait((500, 590), (690, 480), (890, 560), (680, 665), (500, 590))) }
        for (f, v) in [(haut, dessus), (g, gauche), (d, droite)] {
            t += [Trace(forme: f, encre: .papier)] + Trace.gris(v, f) + Trace.traits(f)
        }
        return t
    }

    static let vase = Trace.traits(
        .rond(500, 135, 70, 18),
        .souple((430, 135), (452, 215), (395, 320), (345, 440), (375, 570), (435, 640)),
        .souple((570, 135), (548, 215), (605, 320), (655, 440), (625, 570), (565, 640)),
        .arrondi((435, 640), (465, 660), (535, 660), (565, 640)))

    static let tasse = Trace.traits(
        .rond(440, 230, 190, 45),
        .arrondi((250, 230), (260, 420), (290, 540), (340, 580)),
        .arrondi((630, 230), (620, 420), (590, 540), (540, 580)),
        .arrondi((340, 580), (390, 605), (490, 605), (540, 580)),
        .arrondi((626, 285), (810, 240), (810, 500), (592, 500)))
    static let anseTasse = Forme.souple(ferme: true, (624, 330), (690, 318), (735, 350), (725, 420), (670, 458), (605, 462))
}
