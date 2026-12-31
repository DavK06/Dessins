import Foundation

extension Lecon {
    static let poisson = Lecon(
        id: "poisson",
        niveau: .petits,
        titre: "Le poisson",
        sousTitre: "Un gros ovale et un triangle",
        observation: "Regarde ! Le crayon fait tout le tour, sans se lever.",
        exercice: "À toi ! Repasse sur les ronds.",
        ronds: [.rond(210, 375, 120, 120), .rond(530, 375, 160, 110), .rond(840, 375, 100, 140)],
        etapes: [
            Etape(id: 0, titre: "Le corps", consigne: "Dessine un gros ovale.",
                  formes: [.rond(430, 375, 230, 145)]),
            Etape(id: 1, titre: "La queue", consigne: "Ajoute un triangle derrière.",
                  formes: [.trait((655, 375), (840, 245), (840, 505), (655, 375))]),
            Etape(id: 2, titre: "L'œil et la bouche", consigne: "Un petit rond pour l'œil. Un sourire pour la bouche.",
                  formes: [.rond(310, 335, 20, 20), .arrondi((222, 420), (250, 450), (290, 455), (325, 430))]),
            Etape(id: 3, titre: "Les nageoires", consigne: "Une nageoire en haut, une nageoire en bas.",
                  formes: [.arrondi((370, 236), (400, 150), (500, 150), (530, 244)),
                           .arrondi((390, 517), (410, 590), (480, 590), (500, 513))]),
            Etape(id: 4, titre: "Les bulles", consigne: "Le poisson fait des bulles !",
                  formes: [.rond(150, 300, 24, 24), .rond(110, 210, 18, 18), .rond(155, 130, 28, 28)]),
            Etape(id: 5, titre: "À toi de jouer", consigne: "Mets des couleurs, des écailles et des amis poissons !", formes: [])
        ]
    )

    static let portrait: Lecon = {
        let visage = Dessins.visage().map(\.forme)
        return Lecon(
            id: "portrait",
            niveau: .grands,
            titre: "Le portrait",
            sousTitre: "Construire un visage de face",
            observation: "Un visage commence par un ovale léger. Trace-le d'un geste souple, avec l'épaule plutôt qu'avec les doigts.",
            exercice: "Repasse sur chaque ovale, d'un seul geste et sans appuyer.",
            ronds: [.rond(200, 375, 110, 150), .rond(500, 375, 150, 200), .rond(800, 375, 110, 150)],
            etapes: [
                Etape(id: 0, titre: "L'ovale", consigne: "Trace la tête très légèrement. Le menton est plus étroit que le front.",
                      formes: [visage[0]]),
                Etape(id: 1, titre: "Les repères", consigne: "Une ligne au milieu en hauteur, pour les yeux. Une ligne verticale, pour la symétrie. À peine visibles !",
                      formes: [.trait((302, 375), (698, 375)), .trait((500, 105), (500, 645))]),
                Etape(id: 2, titre: "Les yeux", consigne: "Pose les deux yeux sur la ligne. Garde la largeur d'un œil entre les deux.",
                      formes: Array(visage[1...6])),
                Etape(id: 3, titre: "Les sourcils", consigne: "Deux arcs au-dessus des yeux. Ils donnent déjà une expression.",
                      formes: Array(visage[7...8])),
                Etape(id: 4, titre: "Le nez et la bouche", consigne: "Le bas du nez est à mi-chemin entre les yeux et le menton. La bouche vient juste en dessous.",
                      formes: Array(visage[9...11])),
                Etape(id: 5, titre: "Les oreilles", consigne: "Elles vont de la ligne des yeux au bas du nez.",
                      formes: Array(visage[12...13])),
                Etape(id: 6, titre: "Les cheveux et le caractère",
                      consigne: "Gomme les repères. Dessine les cheveux par mèches plutôt que cheveu par cheveu, puis ajoute ce qui rend ton personnage unique.",
                      formes: [])
            ]
        )
    }()

    static let tasse: Lecon = {
        let formes = Dessins.tasse.map(\.forme)
        return Lecon(
            id: "tasse",
            niveau: .adultes,
            titre: "La tasse",
            sousTitre: "Des ellipses justes, puis la lumière",
            observation: "Un cercle vu de biais devient une ellipse : bien arrondie à ses extrémités, jamais pointue. Trace-la d'un geste continu.",
            exercice: "Repasse sur chaque ellipse. Fais un tour à vide au-dessus de la feuille avant de poser le crayon.",
            ronds: [.rond(210, 375, 150, 45), .rond(540, 375, 150, 85), .rond(840, 375, 110, 130)],
            etapes: [
                Etape(id: 0, titre: "Le bord", consigne: "Une ellipse assez plate. Vérifie que ses deux moitiés sont symétriques.",
                      formes: [formes[0]]),
                Etape(id: 1, titre: "Les côtés", consigne: "Deux courbes qui descendent des extrémités de l'ellipse, en se resserrant.",
                      formes: Array(formes[1...2])),
                Etape(id: 2, titre: "Le fond", consigne: "Un arc parallèle au bord : c'est l'avant d'une ellipse dont on ne voit pas l'arrière.",
                      formes: [formes[3]]),
                Etape(id: 3, titre: "L'anse", consigne: "Le vide intérieur d'abord, le contour extérieur ensuite.",
                      formes: [Dessins.anseTasse, formes[4]]),
                Etape(id: 4, titre: "Le café", consigne: "Une seconde ellipse, un peu plus bas et plus petite, donne la surface du liquide.",
                      formes: [.rond(440, 243, 165, 28)]),
                Etape(id: 5, titre: "La lumière",
                      consigne: "Choisis d'où vient la lumière. Hachure le côté opposé, assombris le café, puis pose l'ombre sur la table.",
                      formes: [])
            ]
        )
    }()
}
