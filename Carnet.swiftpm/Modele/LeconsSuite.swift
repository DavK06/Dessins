import Foundation

extension Lecon {
    static let fleur: Lecon = {
        let petales = (0..<6).map { i -> Forme in
            let a: CGFloat = CGFloat(i) * CGFloat.pi / 3
            return .rond(500 + 112 * cos(a), 250 + 112 * sin(a), 57, 57)
        }
        return Lecon(
            id: "fleur", niveau: .petits, titre: "La fleur", sousTitre: "Des ronds autour d'un rond",
            observation: "Regarde ! On fait un petit rond, puis un autre, puis encore un autre.",
            exercice: "À toi ! Repasse sur les ronds.",
            ronds: [.rond(210, 375, 90, 90), .rond(500, 375, 120, 120), .rond(815, 375, 145, 145)],
            etapes: [
                Etape(id: 0, titre: "Le cœur", consigne: "Dessine un rond au milieu.", formes: [.rond(500, 250, 55, 55)]),
                Etape(id: 1, titre: "Les pétales", consigne: "Fais des ronds tout autour. Compte-les : il y en a six !", formes: petales),
                Etape(id: 2, titre: "La tige", consigne: "Une longue ligne qui descend.",
                      formes: [.arrondi((500, 420), (480, 510), (520, 600), (500, 700))]),
                Etape(id: 3, titre: "Les feuilles", consigne: "Une feuille de chaque côté.",
                      formes: [.souple(ferme: true, (500, 590), (440, 530), (350, 520), (400, 585)),
                               .souple(ferme: true, (506, 630), (560, 565), (655, 550), (605, 620))]),
                Etape(id: 4, titre: "À toi de jouer", consigne: "Mets des couleurs. Ajoute un soleil, de l'herbe ou une abeille !", formes: [])
            ])
    }()

    static let papillon: Lecon = {
        let tachesGauche: [Forme] = [.rond(255, 250, 45, 45), .rond(355, 335, 22, 22), .rond(340, 555, 32, 32)]
        let antenne = Forme.arrondi((488, 215), (470, 150), (430, 110), (395, 105))
        return Lecon(
            id: "papillon", niveau: .enfants, titre: "Le papillon", sousTitre: "Pareil des deux côtés",
            observation: "Un papillon est symétrique : ce qu'il y a à gauche se retrouve à droite, comme dans un miroir.",
            exercice: "Repasse sur les ronds. Essaie d'aller à la même vitesse sur les trois.",
            ronds: [.rond(220, 375, 130, 100), .rond(500, 375, 70, 150), .rond(780, 375, 130, 100)],
            etapes: [
                Etape(id: 0, titre: "Le corps", consigne: "Un petit rond pour la tête, un ovale long et fin pour le corps.",
                      formes: [.rond(500, 245, 34, 34), .rond(500, 390, 24, 112)]),
                Etape(id: 1, titre: "Les ailes du haut", consigne: "Dessine l'aile gauche, puis la même à droite. Regarde l'autre côté pendant que tu traces.",
                      formes: [Dessins.aileHaute, Dessins.aileHaute.miroir]),
                Etape(id: 2, titre: "Les ailes du bas", consigne: "Elles sont plus petites et bien rondes.",
                      formes: [Dessins.aileBasse, Dessins.aileBasse.miroir]),
                Etape(id: 3, titre: "Les antennes", consigne: "Deux courbes qui s'écartent, en partant de la tête.",
                      formes: [antenne, antenne.miroir]),
                Etape(id: 4, titre: "Les motifs", consigne: "Chaque tache a sa jumelle de l'autre côté.",
                      formes: tachesGauche + tachesGauche.map(\.miroir)),
                Etape(id: 5, titre: "À toi de jouer", consigne: "Invente tes motifs. N'oublie pas le miroir : pareil à gauche et à droite !", formes: [])
            ])
    }()

    static let renard: Lecon = {
        func paire(_ f: Forme) -> [Forme] { [f, f.miroir] }
        return Lecon(
            id: "renard", niveau: .grands, titre: "Le renard", sousTitre: "Une tête en angles et en pentes",
            observation: "Même une tête très anguleuse commence par des ovales légers, pour placer la masse avant les détails.",
            exercice: "Repasse sur chaque ovale sans appuyer.",
            ronds: [.rond(215, 375, 130, 95), .rond(500, 375, 100, 140), .rond(785, 375, 130, 95)],
            etapes: [
                Etape(id: 0, titre: "La masse", consigne: "Un ovale large et léger : le crâne. Un petit rond en bas : le museau.",
                      formes: [.rond(500, 370, 215, 150), .rond(500, 540, 70, 60)]),
                Etape(id: 1, titre: "Les oreilles", consigne: "Deux grands triangles, larges à la base et bien écartés.",
                      formes: paire(.trait((315, 320), (285, 90), (455, 225)))),
                Etape(id: 2, titre: "Les joues", consigne: "Les joues dépassent sur les côtés, puis descendent en pente jusqu'au museau.",
                      formes: paire(.trait((315, 320), (235, 445), (330, 480), (440, 580), (500, 605))) + [.trait((455, 225), (545, 225))]),
                Etape(id: 3, titre: "Le masque", consigne: "Deux courbes partent des joues, passent sous les yeux et rejoignent le nez : au-dessus, le roux ; en dessous, le blanc.",
                      formes: paire(.arrondi((235, 445), (360, 400), (440, 440), (470, 535)))),
                Etape(id: 4, titre: "Les yeux et le nez", consigne: "Des yeux en amande, légèrement inclinés. Le nez est un triangle arrondi, tout en bas.",
                      formes: paire(.souple(ferme: true, (362, 362), (395, 342), (438, 385), (398, 385)))
                        + [.souple(ferme: true, (470, 540), (530, 540), (500, 575))]),
                Etape(id: 5, titre: "L'intérieur des oreilles", consigne: "Un triangle plus petit dans chaque oreille, avec quelques poils à la base.",
                      formes: paire(.trait((340, 275), (312, 150), (410, 222))) + paire(.trait((345, 275), (355, 235), (368, 262), (380, 225), (392, 245)))),
                Etape(id: 6, titre: "Le pelage", consigne: "Gomme les ovales. Remplace les contours trop droits par de petites mèches, dans le sens du poil, puis ajoute les ombres.", formes: [])
            ])
    }()

    static let montagne: Lecon = {
        let crete = Forme.trait((130, 400), (270, 270), (330, 310), (470, 120), (560, 235), (620, 180), (770, 330), (820, 300), (900, 400))
        let reflet = Forme.ligne(crete.points.map { CGPoint(x: $0.x, y: 400 + (400 - $0.y) * 0.75) })
        func sapin(_ x: CGFloat, _ y: CGFloat, _ k: CGFloat) -> Forme {
            .trait((x, y), (x, y - 25 * k), (x - 42 * k, y - 25 * k), (x - 18 * k, y - 75 * k), (x - 32 * k, y - 75 * k),
                   (x, y - 150 * k), (x + 32 * k, y - 75 * k), (x + 18 * k, y - 75 * k), (x + 42 * k, y - 25 * k), (x, y - 25 * k))
        }
        return Lecon(
            id: "montagne", niveau: .adultes, titre: "La montagne et le lac", sousTitre: "Un paysage et son reflet",
            observation: "Avant un paysage, délie ton geste : de grandes ellipses, tracées avec le bras entier.",
            exercice: "Repasse sur chaque ellipse, d'un mouvement continu et léger.",
            ronds: [.rond(225, 375, 160, 70), .rond(540, 375, 110, 110), .rond(815, 375, 120, 60)],
            etapes: [
                Etape(id: 0, titre: "La rive", consigne: "Une horizontale près du milieu de la page, pour laisser de la place au reflet en dessous.",
                      formes: [.trait((60, 400), (940, 400))]),
                Etape(id: 1, titre: "La crête", consigne: "Des pentes inégales : une montagne symétrique paraît artificielle.", formes: [crete]),
                Etape(id: 2, titre: "Lumière et ombre", consigne: "Depuis chaque sommet, une ligne brisée sépare le versant éclairé du versant à l'ombre.",
                      formes: [.trait((470, 120), (455, 190), (490, 240), (460, 300), (500, 400)),
                               .trait((270, 270), (280, 320), (262, 400)), .trait((620, 180), (635, 250), (612, 310), (640, 400))]),
                Etape(id: 3, titre: "Les sapins", consigne: "Quelques sapins de tailles variées, groupés d'un côté. Trois suffisent à donner l'échelle.",
                      formes: [sapin(150, 425, 1.0), sapin(220, 440, 1.3), sapin(305, 420, 0.8)]),
                Etape(id: 4, titre: "Le reflet", consigne: "La montagne à l'envers, un peu écrasée, d'un trait plus léger.", formes: [reflet]),
                Etape(id: 5, titre: "L'eau", consigne: "Quelques horizontales courtes coupent le reflet : c'est elles qui font la surface.",
                      formes: [.trait((380, 470), (520, 470)), .trait((560, 510), (700, 510)), .trait((420, 550), (500, 550)), .trait((600, 450), (680, 450))]),
                Etape(id: 6, titre: "Les valeurs", consigne: "Sapins foncés, versants à l'ombre en gris moyen, ciel presque blanc. Étire les ombres de l'eau à l'horizontale.", formes: [])
            ])
    }()
}
