import Foundation

/// Portrait (ados et adultes).
extension Galerie {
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
