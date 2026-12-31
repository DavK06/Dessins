import Foundation

struct Etape: Identifiable {
    let id: Int
    let titre: String
    let consigne: String
    let formes: [Forme]
}

struct Lecon {
    let id: String
    let titre: String
    let sousTitre: String
    let observation: String
    let exercice: String
    let ronds: [Forme]
    let etapes: [Etape]

    static let chat = Lecon(
        id: "chat",
        titre: "Le chat",
        sousTitre: "Un animal construit avec des ronds",
        observation: "Regarde : un rond se dessine d'un seul geste, avec tout le bras. On part d'en haut et on revient au point de départ.",
        exercice: "À toi ! Repasse sur chaque rond, d'un seul geste.",
        ronds: [
            .rond(210, 375, 110, 110),
            .rond(500, 375, 130, 100),
            .rond(790, 375, 90, 150)
        ],
        etapes: [
            Etape(id: 0, titre: "La tête",
                  consigne: "Dessine un rond un peu large. N'appuie pas fort : c'est un trait de construction.",
                  formes: [.rond(500, 230, 130, 110)]),
            Etape(id: 1, titre: "Le corps",
                  consigne: "Sous la tête, ajoute un grand œuf. Il touche la tête.",
                  formes: [.rond(500, 510, 150, 180)]),
            Etape(id: 2, titre: "Les oreilles",
                  consigne: "Pose deux triangles sur la tête, un de chaque côté.",
                  formes: [.trait((395, 165), (385, 60), (470, 123)),
                           .trait((530, 123), (615, 60), (605, 165))]),
            Etape(id: 3, titre: "Le visage",
                  consigne: "Deux yeux au milieu de la tête, un petit nez en triangle, puis la bouche.",
                  formes: [.rond(450, 215, 14, 20), .rond(550, 215, 14, 20),
                           .trait((485, 252), (515, 252), (500, 270), (485, 252)),
                           courbe((500, 270), (498, 296), (466, 298), (458, 280)),
                           courbe((500, 270), (502, 296), (534, 298), (542, 280))]),
            Etape(id: 4, titre: "Les moustaches",
                  consigne: "Trois traits rapides de chaque côté. Lève le crayon en fin de geste.",
                  formes: [.trait((430, 255), (320, 235)), .trait((430, 268), (315, 270)), .trait((432, 281), (325, 305)),
                           .trait((570, 255), (680, 235)), .trait((570, 268), (685, 270)), .trait((568, 281), (675, 305))]),
            Etape(id: 5, titre: "Les pattes et la queue",
                  consigne: "Deux petits ronds aplatis en bas, puis une longue queue qui s'enroule.",
                  formes: [.rond(445, 675, 50, 28), .rond(555, 675, 50, 28),
                           courbe((636, 585), (790, 620), (810, 440), (705, 430))]),
            Etape(id: 6, titre: "À toi de jouer",
                  consigne: "Repasse les traits que tu veux garder, puis invente : des rayures, des couleurs, un collier…",
                  formes: [])
        ]
    )

    private static func courbe(_ a: (CGFloat, CGFloat), _ b: (CGFloat, CGFloat),
                               _ c: (CGFloat, CGFloat), _ d: (CGFloat, CGFloat)) -> Forme {
        .courbe(CGPoint(x: a.0, y: a.1), CGPoint(x: b.0, y: b.1),
                CGPoint(x: c.0, y: c.1), CGPoint(x: d.0, y: d.1))
    }
}
