import Foundation

let coursSuite: [Cours] = [
    Cours(id: "tailles", niveau: .petits, titre: "Grand et petit", sousTitre: "Jouer avec les tailles", pages: [
        PageCours(titre: "Trois poissons", texte: "Un petit poisson, un moyen, et un très grand. C'est le même dessin, en plus grand !",
                  genre: .notion(Illustration("Trois poissons de tailles différentes",
                    Dessins.petitPoisson(120, 250, taille: 0.6), Dessins.petitPoisson(330, 470, taille: 1),
                    Dessins.petitPoisson(660, 330, taille: 1.6)))),
        PageCours(titre: "Cherche le plus petit", texte: "Touche le plus petit poisson.",
                  genre: .question([
                    Illustration("Un grand poisson", Dessins.petitPoisson(430, 375, taille: 2.2)),
                    Illustration("Un poisson moyen", Dessins.petitPoisson(450, 375, taille: 1.3)),
                    Illustration("Un tout petit poisson", Dessins.petitPoisson(475, 375, taille: 0.6))
                  ], bonne: 2, explication: "Oui, il est tout petit petit !")),
        PageCours(titre: "La chenille", texte: "Dessine une grosse tête ronde. Puis des ronds de plus en plus petits.",
                  genre: .observation(Illustration("Une chenille faite de ronds", Dessins.chenille),
                                      aVerifier: "Montre le plus grand rond. Montre le plus petit !")),
        PageCours(titre: "À toi !", texte: "Dessine quelque chose de très grand à côté de quelque chose de tout petit.",
                  genre: .creation(idees: ["Un éléphant et une souris", "Une grande maison et une fourmi", "Un papa ours et son bébé"]))
    ]),

    Cours(id: "matieres", niveau: .enfants, titre: "Poils, plumes, écailles", sousTitre: "Donner envie de toucher le dessin", pages: [
        PageCours(titre: "Un petit trait qui se répète",
                  texte: "Des poils : des petits traits. Des plumes : des langues avec une ligne au milieu. Des écailles : des vagues décalées.",
                  genre: .notion(Illustration("Des poils, des plumes et des écailles",
                    Dessins.matiere(.poils, 90, 240), Dessins.matiere(.plumes, 385, 240), Dessins.matiere(.ecailles, 680, 240),
                    etiquettes: [Etiquette(texte: "poils", position: CGPoint(x: 205, y: 510)),
                                 Etiquette(texte: "plumes", position: CGPoint(x: 500, y: 510)),
                                 Etiquette(texte: "écailles", position: CGPoint(x: 795, y: 510))]))),
        PageCours(titre: "Et pour un poisson ?", texte: "Quelle matière choisis-tu pour son corps ?",
                  genre: .question([
                    Illustration("Des écailles", Dessins.matiere(.ecailles, 385, 240)).ajustee(sur: CGRect(x: 220, y: 95, width: 560, height: 560)),
                    Illustration("Des poils", Dessins.matiere(.poils, 385, 240)).ajustee(sur: CGRect(x: 220, y: 95, width: 560, height: 560)),
                    Illustration("Des plumes", Dessins.matiere(.plumes, 385, 240)).ajustee(sur: CGRect(x: 220, y: 95, width: 560, height: 560))
                  ], bonne: 0, explication: "Oui, des écailles ! Chaque rangée se glisse entre celles du dessus.")),
        PageCours(titre: "Le hérisson",
                  texte: "Dessine d'abord le museau pointu et le ventre. Puis ajoute les piquants, rangée après rangée, tous dans le même sens.",
                  genre: .observation(Illustration("Un hérisson", Dessins.herisson),
                                      aVerifier: "Tes piquants partent-ils vers l'arrière ? Le museau est-il resté tout lisse ?")),
        PageCours(titre: "Un animal à toucher", texte: "Dessine un animal et remplis-le avec sa matière.",
                  genre: .creation(idees: ["Un mouton tout bouclé", "Un dragon à écailles", "Un animal moitié plumes, moitié poils"]))
    ]),

    Cours(id: "quatre-pattes", niveau: .grands, titre: "Les animaux à quatre pattes", sousTitre: "Construire un corps qui tient debout", pages: [
        PageCours(titre: "Deux ovales et un rond",
                  texte: "Chien, cheval ou chat : commence par un grand ovale pour la poitrine, un plus petit pour le bassin et un rond pour la tête. Relie-les par la ligne du dos.",
                  genre: .notion(Illustration("Les ovales de construction d'un chien", Dessins.chienOvales,
                    etiquettes: [Etiquette(texte: "bassin", position: CGPoint(x: 365, y: 450)),
                                 Etiquette(texte: "poitrine", position: CGPoint(x: 600, y: 475)),
                                 Etiquette(texte: "tête", position: CGPoint(x: 870, y: 150))]))),
        PageCours(titre: "Le pli de la patte arrière",
                  texte: "La patte arrière fait un zigzag : la cuisse avance, puis la patte repart en arrière avant de redescendre. Ce qui ressemble à un genou à l'envers, c'est le talon !",
                  genre: .notion(Illustration("Un chien avec le zigzag de sa patte arrière", Dessins.chien(),
                    Trace.accents(.trait((350, 340), (385, 455), (325, 535), (345, 640)))))),
        PageCours(titre: "Lequel peut marcher ?", texte: "Compare les pattes arrière.",
                  genre: .question([
                    Illustration("Chien aux pattes droites comme des bâtons", Dessins.chien(pattesPliees: false)),
                    Illustration("Chien aux pattes pliées", Dessins.chien())
                  ], bonne: 1, explication: "Oui ! Ses articulations sont là. L'autre ressemble à une table.")),
        PageCours(titre: "Le chien",
                  texte: "Place les deux ovales et le rond, tout légers. Ajoute le cou, le zigzag des pattes, puis entoure le tout d'un seul contour.",
                  genre: .observation(Illustration("Un chien de profil", Dessins.chien()),
                                      aVerifier: "La poitrine est-elle plus grosse que le bassin ? Les pattes arrivent-elles à la même hauteur au sol ?")),
        PageCours(titre: "Ton animal", texte: "Garde la même construction et change les proportions : pattes longues, cou immense, grosse tête…",
                  genre: .creation(idees: ["Un cheval", "Une girafe", "Un loup qui hurle"]))
    ]),

    Cours(id: "composition", niveau: .adultes, titre: "Composer un paysage", sousTitre: "Placer, simplifier, creuser l'espace", pages: [
        PageCours(titre: "La règle des tiers",
                  texte: "Divise le cadre en trois, dans les deux sens. Pose l'horizon sur une ligne et le sujet près d'un croisement : le regard circule au lieu de s'arrêter au centre. C'est un repère, pas une loi.",
                  genre: .notion(Illustration("Un arbre placé sur un tiers du cadre", Dessins.paysageCadre(tiers: true, reperes: true)))),
        PageCours(titre: "Le lointain pâlit",
                  texte: "L'air éclaircit ce qui est loin. Trois valeurs suffisent : foncée devant, moyenne au milieu, claire au fond. La profondeur apparaît avant le moindre détail.",
                  genre: .notion(Illustration("Trois plans, du plus foncé au plus clair", Dessins.plansDeValeur))),
        PageCours(titre: "Où sont les tiers ?", texte: "Quelle image suit la règle des tiers ?",
                  genre: .question([
                    Illustration("Arbre et horizon au centre", Dessins.paysageCadre(tiers: false)),
                    Illustration("Arbre et horizon décalés", Dessins.paysageCadre(tiers: true))
                  ], bonne: 1, explication: "Oui. L'autre, parfaitement centrée, est plus figée : un choix possible, si c'est l'effet voulu.")),
        PageCours(titre: "L'arbre et la montagne",
                  texte: "Trace le cadre et marque les tiers. Place l'arbre, la lune et la ligne de terre, puis la crête. Termine par trois valeurs, de la plus claire à la plus foncée.",
                  genre: .observation(Illustration("Un arbre devant des montagnes, avec la lune", Dessins.paysageCompose),
                                      aVerifier: "L'arbre et la lune sont-ils près des lignes de tiers ? Le premier plan est-il le plus foncé ?")),
        PageCours(titre: "Ta fenêtre", texte: "Fais trois vignettes rapides du même paysage avec trois cadrages, puis développe la meilleure.",
                  genre: .creation(idees: ["La vue de ta fenêtre", "Un souvenir de vacances", "Un arbre seul, très près ou très loin"]))
    ])
]
