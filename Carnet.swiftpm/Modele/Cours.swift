import Foundation

struct PageCours {
    enum Genre {
        /// Une idée expliquée par un dessin qui se trace.
        case notion(Illustration)
        /// Un exercice pour l'œil : choisir la bonne image.
        case question([Illustration], bonne: Int, explication: String)
        /// Dessiner d'après un modèle placé à côté de la feuille, puis comparer.
        case observation(Illustration, aVerifier: String)
        /// Inventer avec ce qu'on vient d'apprendre.
        case creation(idees: [String])
    }

    let titre: String
    let texte: String
    let genre: Genre
}

struct Cours: Identifiable {
    let id: String
    let niveau: Niveau
    let titre: String
    let sousTitre: String
    let pages: [PageCours]

    /// Nom du fichier où est gardé le dessin d'une page.
    func nomDessin(_ numero: Int) -> String { "cours-\(id)-\(numero)" }

    var couverture: Illustration? {
        for page in pages {
            if case let .observation(modele, _) = page.genre { return modele }
        }
        return nil
    }

    static func pour(_ niveau: Niveau) -> [Cours] { tous.filter { $0.niveau == niveau } }
    static let tous: [Cours] = [petits, enfants, grands, adultes, coursSuite, CoursNouveaux.tous].flatMap { $0 }
}

// MARK: 3-5 ans

private let petits: [Cours] = [
    Cours(id: "lignes", niveau: .petits, titre: "Les lignes", sousTitre: "Droite, vague, zigzag", pages: [
        PageCours(titre: "Trois lignes",
                  texte: "La ligne droite file tout droit. La vague monte et descend. Le zigzag a des pointes.",
                  genre: .notion(Illustration("Une ligne droite, une vague et un zigzag",
                    Trace.traits(.trait((150, 160), (850, 160)),
                                 .vague(150, 375, longueur: 700, hauteur: 60, bosses: 3),
                                 .trait((150, 640), (267, 530), (383, 640), (500, 530), (617, 640), (733, 530), (850, 640)))))),
        PageCours(titre: "Cherche la vague", texte: "Touche la vague.",
                  genre: .question([
                    Illustration("Un zigzag", Trace.traits(.trait((150, 450), (290, 300), (430, 450), (570, 300), (710, 450), (850, 300)))),
                    Illustration("Une vague", Trace.traits(.vague(150, 375, longueur: 700, hauteur: 90, bosses: 2))),
                    Illustration("Une ligne droite", Trace.traits(.trait((150, 375), (850, 375))))
                  ], bonne: 1, explication: "Oui, c'est la vague ! Elle est toute ronde, sans pointe.")),
        PageCours(titre: "La pluie et la mer",
                  texte: "Regarde l'image. Dessine un nuage, la pluie toute droite, et la mer avec des vagues.",
                  genre: .observation(Illustration("Un nuage, la pluie et la mer", Dessins.nuagePluieMer),
                                      aVerifier: "Trouve ta pluie, puis trouve tes vagues !")),
        PageCours(titre: "À toi !", texte: "Invente un dessin avec des lignes droites, des vagues et des zigzags.",
                  genre: .creation(idees: ["Un serpent qui ondule", "Un orage avec des éclairs", "Un monstre aux cheveux en zigzag"]))
    ]),
    Cours(id: "formes", niveau: .petits, titre: "Les formes", sousTitre: "Rond, carré, triangle", pages: [
        PageCours(titre: "Trois formes", texte: "Le rond tourne. Le carré a quatre côtés. Le triangle a trois pointes.",
                  genre: .notion(Illustration("Un rond, un carré et un triangle",
                    Trace.traits(.rond(200, 375, 120, 120), .rectangle(385, 260, 230, 230),
                                 .trait((800, 250), (930, 490), (670, 490), (800, 250)))))),
        PageCours(titre: "Cherche le triangle", texte: "Touche le triangle.",
                  genre: .question([
                    Illustration("Un triangle", Trace.traits(.trait((500, 170), (730, 570), (270, 570), (500, 170)))),
                    Illustration("Un rond", Trace.traits(.rond(500, 375, 210, 210))),
                    Illustration("Un carré", Trace.traits(.rectangle(300, 175, 400, 400)))
                  ], bonne: 0, explication: "Oui ! Un, deux, trois pointes : c'est le triangle.")),
        PageCours(titre: "La maison",
                  texte: "Regarde la maison : un carré, un triangle pour le toit, un rond pour le soleil. Dessine-la sur ta feuille.",
                  genre: .observation(Illustration("Une maison et un soleil", Dessins.maison),
                                      aVerifier: "Montre avec ton doigt le carré, le triangle et le rond.")),
        PageCours(titre: "À toi !", texte: "Invente un dessin avec des ronds, des carrés et des triangles.",
                  genre: .creation(idees: ["Un robot", "Un château", "Un train"]))
    ]),
    Cours(id: "bonhomme", niveau: .petits, titre: "Le bonhomme", sousTitre: "La tête, le corps, les bras, les jambes", pages: [
        PageCours(titre: "Un bonhomme, c'est quoi ?",
                  texte: "Une tête, un corps, deux bras et deux jambes. Montre les mêmes sur toi !",
                  genre: .notion(Illustration("Un bonhomme qui se dessine", Dessins.bonhomme()))),
        PageCours(titre: "Oh, il manque quelque chose !", texte: "Touche le bonhomme qui n'a pas de bras.",
                  genre: .question([
                    Illustration("Un bonhomme entier", Dessins.bonhomme()),
                    Illustration("Un bonhomme sans bras", Dessins.bonhomme(bras: false))
                  ], bonne: 1, explication: "Bien vu ! Lui, il ne peut pas faire coucou.")),
        PageCours(titre: "Dessine-le", texte: "Regarde le bonhomme et dessine le tien. Commence par la tête.",
                  genre: .observation(Illustration("Un bonhomme", Dessins.bonhomme()),
                                      aVerifier: "Compte : une tête, un corps, deux bras, deux jambes. Tout y est ?")),
        PageCours(titre: "À toi !", texte: "Maintenant, dessine quelqu'un que tu aimes.",
                  genre: .creation(idees: ["Toi, avec tes cheveux", "Ta famille qui se donne la main", "Un bonhomme avec un grand chapeau"]))
    ])
]

// MARK: 6-8 ans

private let enfants: [Cours] = [
    Cours(id: "formes-cachees", niveau: .enfants, titre: "Les formes cachées", sousTitre: "Dessiner un animal sans modèle à repasser", pages: [
        PageCours(titre: "Regarde comme un artiste",
                  texte: "Avant de dessiner, cherche les formes simples. Dans un oiseau, il y a un ovale, un rond et un triangle.",
                  genre: .notion(Illustration("Les formes simples d'un oiseau", Dessins.oiseauFormes))),
        PageCours(titre: "Puis habille les formes",
                  texte: "Ensuite, on relie les formes, on ajoute l'aile, l'œil et les pattes. Les traits du milieu disparaissent.",
                  genre: .notion(Illustration("L'oiseau terminé", Dessins.oiseau))),
        PageCours(titre: "Et le poisson ?", texte: "Quelles formes choisis-tu pour dessiner un poisson ?",
                  genre: .question([
                    Illustration("Deux carrés", Trace.accents(.rectangle(160, 250, 250, 250), .rectangle(560, 250, 250, 250))),
                    Illustration("Un ovale et un triangle",
                                 Trace.accents(.rond(390, 375, 220, 130), .trait((640, 375), (830, 250), (830, 500), (640, 375))))
                  ], bonne: 1, explication: "Oui : un ovale pour le corps, un triangle pour la queue !")),
        PageCours(titre: "L'oiseau",
                  texte: "Dessine l'oiseau sur ta feuille. Commence par l'ovale et le rond, sans appuyer. Les détails viennent à la fin.",
                  genre: .observation(Illustration("Un oiseau", Dessins.oiseau),
                                      aVerifier: "La tête est-elle plus petite que le corps ? Est-elle bien en haut, d'un côté ?")),
        PageCours(titre: "Ton animal", texte: "Choisis un animal. Quelles formes vois-tu ? Dessine-les d'abord, puis habille-les.",
                  genre: .creation(idees: ["Une tortue", "Un lapin", "Un animal qui n'existe pas"]))
    ]),
    Cours(id: "emotions", niveau: .enfants, titre: "Les émotions", sousTitre: "Faire parler un visage", pages: [
        PageCours(titre: "Les sourcils parlent",
                  texte: "Content : les sourcils sont ronds et la bouche remonte.",
                  genre: .notion(Illustration("Un visage content", Dessins.emotion(.joie)))),
        PageCours(titre: "Change deux traits",
                  texte: "Même tête, mêmes yeux ! Les sourcils penchent vers le nez, la bouche descend : il est en colère.",
                  genre: .notion(Illustration("Un visage en colère", Dessins.emotion(.colere)))),
        PageCours(titre: "Qui est triste ?", texte: "Regarde bien les sourcils et la bouche.",
                  genre: .question([
                    Illustration("Un visage en colère", Dessins.emotion(.colere)),
                    Illustration("Un visage content", Dessins.emotion(.joie)),
                    Illustration("Un visage triste", Dessins.emotion(.tristesse))
                  ], bonne: 2, explication: "Oui ! Ses sourcils remontent au milieu et sa bouche tombe.")),
        PageCours(titre: "Oh, quelle surprise !",
                  texte: "Dessine ce visage surpris. Regarde où sont les sourcils et la forme de la bouche.",
                  genre: .observation(Illustration("Un visage surpris", Dessins.emotion(.surprise)),
                                      aVerifier: "Tes sourcils sont-ils bien hauts ? Ta bouche est-elle ouverte en ovale ?")),
        PageCours(titre: "Et toi ?", texte: "Fais une grimace devant un miroir et dessine-la.",
                  genre: .creation(idees: ["Quelqu'un qui a très sommeil", "Un chat fâché", "Un soleil timide"]))
    ]),
    Cours(id: "profondeur", niveau: .enfants, titre: "Devant, derrière", sousTitre: "Créer un paysage profond", pages: [
        PageCours(titre: "Près, c'est grand",
                  texte: "Ce qui est près est grand et posé plus bas sur la feuille. Ce qui est loin est petit et posé plus haut.",
                  genre: .notion(Illustration("Trois arbres de plus en plus loin",
                    Trace.traits(.trait((40, 330), (960, 330))),
                    Dessins.arbre(760, sol: 380, taille: 0.45), Dessins.arbre(560, sol: 470, taille: 0.85),
                    Dessins.arbre(270, sol: 670, taille: 1.6)))),
        PageCours(titre: "Devant, ça cache",
                  texte: "Ce qui est devant cache un morceau de ce qui est derrière. On ne dessine pas la partie cachée.",
                  genre: .notion(Illustration("Un arbre en cache un autre",
                    Dessins.arbre(600, sol: 560, taille: 1.25), Dessins.arbre(410, sol: 660, taille: 1.65)))),
        PageCours(titre: "Trouve l'image profonde", texte: "Dans quelle image a-t-on envie d'entrer ?",
                  genre: .question([
                    Illustration("Des arbres alignés, de même taille", Dessins.arbre(200, sol: 560, taille: 1),
                                 Dessins.arbre(500, sol: 560, taille: 1), Dessins.arbre(800, sol: 560, taille: 1)),
                    Illustration("Des arbres de tailles différentes", Dessins.arbre(790, sol: 400, taille: 0.5),
                                 Dessins.arbre(560, sol: 480, taille: 0.9), Dessins.arbre(320, sol: 670, taille: 1.6))
                  ], bonne: 1, explication: "Oui ! Les tailles changent et les arbres se cachent : on voit la distance.")),
        PageCours(titre: "Le petit bois",
                  texte: "Dessine ce paysage. Commence par le grand arbre de devant, puis ceux qui sont derrière.",
                  genre: .observation(Illustration("Une colline et trois arbres",
                    Trace.traits(.arrondi((40, 370), (300, 270), (650, 330), (960, 230))),
                    Dessins.arbre(800, sol: 430, taille: 0.55), Dessins.arbre(570, sol: 520, taille: 0.95),
                    Dessins.arbre(300, sol: 690, taille: 1.65)),
                    aVerifier: "Ton arbre de devant est-il le plus grand et le plus bas ?")),
        PageCours(titre: "Ton paysage", texte: "Dessine un endroit avec quelque chose de très près et quelque chose de très loin.",
                  genre: .creation(idees: ["La plage, avec un bateau au loin", "Une montagne derrière ta maison", "Une planète et des fusées"]))
    ])
]

// MARK: 9-12 ans

private let grands: [Cours] = [
    Cours(id: "visage", niveau: .grands, titre: "Le visage", sousTitre: "Placer les yeux, le nez et la bouche", pages: [
        PageCours(titre: "Les yeux sont au milieu",
                  texte: "On les place souvent trop haut ! La ligne des yeux coupe la tête en deux : il faut de la place pour le front et les cheveux.",
                  genre: .notion(Illustration("Un visage avec ses lignes de repère", Dessins.visage(reperes: true),
                    etiquettes: [Etiquette(texte: "yeux", position: CGPoint(x: 840, y: 375)),
                                 Etiquette(texte: "nez", position: CGPoint(x: 800, y: 510)),
                                 Etiquette(texte: "bouche", position: CGPoint(x: 760, y: 560))]))),
        PageCours(titre: "Le reste suit",
                  texte: "Le bas du nez est à mi-chemin entre les yeux et le menton. La bouche est juste en dessous. Entre les deux yeux, il y a la largeur d'un œil.",
                  genre: .notion(Illustration("Un œil de large entre les deux yeux", Dessins.visage(),
                    Trace.accents(.trait((380, 420), (460, 420)), .trait((460, 435), (540, 435)), .trait((540, 420), (620, 420)))))),
        PageCours(titre: "Lequel est bien placé ?", texte: "Repère la ligne des yeux, puis le milieu de la tête.",
                  genre: .question([
                    Illustration("Visage aux yeux trop hauts", Dessins.visage(yeux: 260)),
                    Illustration("Visage aux yeux au milieu", Dessins.visage())
                  ], bonne: 1, explication: "Exact : ses yeux sont à mi-hauteur. L'autre n'a presque plus de front.")),
        PageCours(titre: "Construis un visage",
                  texte: "Trace un ovale léger, puis la ligne des yeux et celle du milieu. Place ensuite les yeux, le nez, la bouche, et enfin les oreilles.",
                  genre: .observation(Illustration("Un visage de face", Dessins.visage()),
                                      aVerifier: "Les yeux sont-ils à mi-hauteur ? Les oreilles vont-elles des yeux jusqu'au bas du nez ?")),
        PageCours(titre: "Un vrai portrait",
                  texte: "Demande à quelqu'un de poser, ou prends un miroir. Garde les repères, puis cherche ce qui rend ce visage unique.",
                  genre: .creation(idees: ["Quelqu'un de ta famille", "Un héros de manga avec de très grands yeux", "Toi dans vingt ans"]))
    ]),
    Cours(id: "ombre", niveau: .grands, titre: "Ombre et lumière", sousTitre: "Transformer un rond en boule", pages: [
        PageCours(titre: "Un rond est plat",
                  texte: "Sans ombre, impossible de savoir si c'est une assiette ou un ballon.",
                  genre: .notion(Illustration("Un simple rond", Trace.traits(.rond(500, 330, 200, 200))))),
        PageCours(titre: "La lumière donne le volume",
                  texte: "Choisis d'où vient la lumière. Le côté opposé s'assombrit peu à peu, et la boule fait une ombre sur le sol.",
                  genre: .notion(Illustration("Une boule éclairée par la gauche", Dessins.boule(lumiereAGauche: true),
                    Trace.accents(.trait((180, 60), (300, 165)), .trait((262, 160), (300, 165), (292, 128))),
                    etiquettes: [Etiquette(texte: "lumière", position: CGPoint(x: 160, y: 35)),
                                 Etiquette(texte: "ombre portée", position: CGPoint(x: 800, y: 610))]))),
        PageCours(titre: "Les hachures",
                  texte: "Au crayon, on assombrit avec des traits parallèles. Pour aller plus foncé, on en croise d'autres par-dessus.",
                  genre: .notion(Illustration("Trois carrés de plus en plus foncés",
                    Trace.traits(.rectangle(90, 260, 230, 230), .rectangle(385, 260, 230, 230), .rectangle(680, 260, 230, 230)),
                    Trace.hachures(angle: 0.9, pas: 28) { $0.x > 95 && $0.x < 315 && $0.y > 265 && $0.y < 485 },
                    Trace.hachures(angle: 0.9, pas: 14) { $0.x > 390 && $0.x < 610 && $0.y > 265 && $0.y < 485 },
                    Trace.hachures(angle: 0.9, pas: 14) { $0.x > 685 && $0.x < 905 && $0.y > 265 && $0.y < 485 },
                    Trace.hachures(angle: -0.7, pas: 14) { $0.x > 685 && $0.x < 905 && $0.y > 265 && $0.y < 485 }))),
        PageCours(titre: "D'où vient la lumière ?", texte: "Touche la boule éclairée par la droite.",
                  genre: .question([
                    Illustration("Boule sombre à gauche", Dessins.boule(lumiereAGauche: false)),
                    Illustration("Boule sombre à droite", Dessins.boule(lumiereAGauche: true))
                  ], bonne: 0, explication: "Oui ! L'ombre est à gauche, donc la lumière vient de la droite.")),
        PageCours(titre: "La boule",
                  texte: "Trace un cercle léger, puis hachure le côté dans l'ombre. Croise les traits là où c'est le plus foncé. Termine par l'ombre au sol.",
                  genre: .observation(Illustration("Une boule hachurée", Dessins.boule(lumiereAGauche: true, hachuree: true)),
                                      aVerifier: "As-tu laissé une zone toute blanche du côté de la lumière ? L'ombre au sol part-elle du bon côté ?")),
        PageCours(titre: "Un vrai fruit", texte: "Pose un fruit près d'une lampe. Repère l'ombre avant de dessiner, puis hachure.",
                  genre: .creation(idees: ["Une pomme", "Un œuf dans un coquetier", "Une planète éclairée par son étoile"]))
    ]),
    Cours(id: "mouvement", niveau: .grands, titre: "Le mouvement", sousTitre: "Des personnages qui bougent", pages: [
        PageCours(titre: "La ligne d'action",
                  texte: "Avant le personnage, trace une seule grande courbe : l'élan du corps, de la tête au pied. Tout le reste s'accroche dessus.",
                  genre: .notion(Illustration("Un coureur et sa ligne d'action", Dessins.coureur(mouvement: true, action: true)))),
        PageCours(titre: "Une ligne droite ne bouge pas",
                  texte: "Ici, la ligne d'action est toute droite : le personnage attend. Plus elle est penchée ou courbée, plus il y a d'énergie.",
                  genre: .notion(Illustration("Un personnage immobile", Dessins.coureur(mouvement: false, action: true)))),
        PageCours(titre: "Qui est en mouvement ?", texte: "Imagine la ligne d'action de chacun.",
                  genre: .question([
                    Illustration("Personnage qui court", Dessins.coureur(mouvement: true)),
                    Illustration("Personnage debout", Dessins.coureur(mouvement: false))
                  ], bonne: 0, explication: "Oui ! Son corps penche en avant, et bras et jambes s'écartent.")),
        PageCours(titre: "Le coureur",
                  texte: "Trace d'abord la ligne d'action. Ajoute la tête, la poitrine et le bassin en ovales, puis les bras et les jambes en deux traits chacun.",
                  genre: .observation(Illustration("Un coureur", Dessins.coureur(mouvement: true)),
                                      aVerifier: "Le corps penche-t-il vers l'avant ? Le bras avant et la jambe avant sont-ils bien pliés ?")),
        PageCours(titre: "Croquis rapides", texte: "Dessine trois personnages en une minute chacun. Juste l'élan, aucun détail !",
                  genre: .creation(idees: ["Quelqu'un qui saute", "Un gardien de but qui plonge", "Un danseur ou une danseuse"]))
    ])
]

// MARK: Ados et adultes

private let adultes: [Cours] = [
    Cours(id: "observer", niveau: .adultes, titre: "Dessiner ce que l'on voit", sousTitre: "Mesurer, comparer, regarder les vides", pages: [
        PageCours(titre: "Oublier le nom des choses",
                  texte: "Quand on pense « vase », on dessine le symbole d'un vase. Commence par sa boîte : compare la largeur et la hauteur totales avant tout détail. Ici, le vase est environ 1,7 fois plus haut que large.",
                  genre: .notion(Illustration("Un vase dans sa boîte", Dessins.vase,
                    Trace.accents(.rectangle(343, 115, 314, 542), .trait((500, 90), (500, 685)))))),
        PageCours(titre: "Mesurer au crayon",
                  texte: "Bras tendu, un œil fermé, aligne la pointe du crayon sur un bord et ton pouce sur l'autre. Garde cette mesure et reporte-la ailleurs : combien de largeurs dans la hauteur ?",
                  genre: .notion(Illustration("La largeur du vase reportée sur sa hauteur", Dessins.vase,
                    Trace.accents(.trait((343, 700), (657, 700)), .trait((343, 685), (343, 715)), .trait((657, 685), (657, 715)),
                                  .trait((760, 657), (760, 343)), .trait((745, 657), (775, 657)), .trait((745, 343), (775, 343)),
                                  .trait((760, 343), (760, 115)), .trait((745, 115), (775, 115))),
                    etiquettes: [Etiquette(texte: "1 largeur", position: CGPoint(x: 865, y: 500)),
                                 Etiquette(texte: "0,7 largeur", position: CGPoint(x: 880, y: 230))]))),
        PageCours(titre: "Dessiner le vide",
                  texte: "L'espace entre l'anse et la tasse est une forme comme une autre, et l'esprit n'a pas de symbole pour elle. Dessine ce vide avec soin : l'anse tombera juste.",
                  genre: .notion(Illustration("Le vide de l'anse d'une tasse", Dessins.tasse,
                    [Trace(forme: Dessins.anseTasse, encre: .aplatAccent)] + Trace.traits(Dessins.anseTasse)))),
        PageCours(titre: "Juger une proportion", texte: "Quel rectangle est exactement deux fois plus haut que large ?",
                  genre: .question([
                    Illustration("Rectangle large", Trace.traits(.rectangle(345, 135, 310, 480))),
                    Illustration("Rectangle étroit", Trace.traits(.rectangle(410, 135, 180, 480))),
                    Illustration("Rectangle moyen", Trace.traits(.rectangle(380, 135, 240, 480)))
                  ], bonne: 2, explication: "Exact. Les autres font environ 1,5 et 2,7 fois leur largeur.")),
        PageCours(titre: "La tasse",
                  texte: "Trace la boîte, puis l'ellipse du bord, les côtés, le fond. Pour l'anse, dessine d'abord le vide intérieur.",
                  genre: .observation(Illustration("Une tasse", Dessins.tasse, Trace.traits(Dessins.anseTasse)),
                                      aVerifier: "Compare la largeur et la hauteur totales, puis la forme du vide de l'anse. Un écart ? Cherche où il commence.")),
        PageCours(titre: "Devant toi", texte: "Pose un objet simple à un mètre. Passe autant de temps à le regarder qu'à le dessiner.",
                  genre: .creation(idees: ["Ta propre tasse", "Une chaise, en dessinant surtout les vides", "Ta main, posée sur la table"]))
    ]),
    Cours(id: "perspective", niveau: .adultes, titre: "La perspective", sousTitre: "Un point de fuite, un espace entier", pages: [
        PageCours(titre: "L'horizon, c'est ton œil",
                  texte: "La ligne d'horizon est à la hauteur de ton regard. Les lignes qui s'éloignent droit devant toi se rejoignent en un point de cette ligne : le point de fuite.",
                  genre: .notion(Illustration("Une route et son point de fuite",
                    Trace.traits(.trait((40, 300), (960, 300)), .trait((180, 720), (500, 300), (820, 720))),
                    Trace.accents(.rond(500, 300, 14, 14)),
                    etiquettes: [Etiquette(texte: "horizon", position: CGPoint(x: 130, y: 265)),
                                 Etiquette(texte: "point de fuite", position: CGPoint(x: 500, y: 245))]))),
        PageCours(titre: "Plus loin, plus petit et plus serré",
                  texte: "Relie le haut et le bas du premier poteau au point de fuite : tous les autres tiennent entre ces deux lignes. Leur écart se resserre en s'éloignant.",
                  genre: .notion(Illustration("Des poteaux entre deux lignes de fuite", Dessins.route(reperes: true)))),
        PageCours(titre: "Quelle route s'éloigne ?", texte: "Cherche où se rejoignent les bords.",
                  genre: .question([
                    Illustration("Route aux bords parallèles", Dessins.route(juste: false)),
                    Illustration("Route aux bords qui se rejoignent", Dessins.route())
                  ], bonne: 1, explication: "Oui. Dans l'autre image, rien ne converge : la route se dresse comme un mur.")),
        PageCours(titre: "La route",
                  texte: "Place l'horizon, puis le point de fuite. Trace la route, le premier poteau et ses deux lignes de fuite. Les autres poteaux viennent en dernier.",
                  genre: .observation(Illustration("Une route bordée de poteaux", Dessins.route()),
                                      aVerifier: "Prolonge mentalement tes lignes : arrivent-elles toutes au même point ? L'écart entre les poteaux diminue-t-il ?")),
        PageCours(titre: "Ton espace", texte: "Dessine un lieu vu de face, avec un seul point de fuite. Trace d'abord l'horizon.",
                  genre: .creation(idees: ["Un couloir et ses portes", "Une allée d'arbres", "Une rue de village"]))
    ]),
    Cours(id: "valeurs", niveau: .adultes, titre: "Les valeurs", sousTitre: "Du blanc au noir, construire un volume", pages: [
        PageCours(titre: "Une échelle de gris",
                  texte: "Une valeur, c'est un degré de clair ou de foncé. Avec cinq valeurs bien séparées, on décrit presque tout. Au Pencil, elles se règlent avec la pression et l'inclinaison.",
                  genre: .notion(Illustration("Cinq valeurs, du clair au foncé",
                    (0..<5).flatMap { i in
                        Trace.gris([0, 0.18, 0.38, 0.6, 0.88][i], .rectangle(75 + CGFloat(i) * 170, 290, 170, 170))
                    },
                    (0..<5).flatMap { i in Trace.traits(.rectangle(75 + CGFloat(i) * 170, 290, 170, 170)) }))),
        PageCours(titre: "Une valeur par plan",
                  texte: "Chaque face reçoit une quantité de lumière différente. Donne-lui sa propre valeur : claire dessus, moyenne d'un côté, foncée de l'autre. Le volume apparaît sans aucun détail.",
                  genre: .notion(Illustration("Un cube en trois valeurs", Dessins.cube(0.04, 0.3, 0.65)))),
        PageCours(titre: "Lequel a du volume ?", texte: "Plisse les yeux : les détails s'effacent et les valeurs restent.",
                  genre: .question([
                    Illustration("Cube aux trois valeurs distinctes", Dessins.cube(0.04, 0.3, 0.65)),
                    Illustration("Cube d'une seule valeur", Dessins.cube(0.3, 0.3, 0.3, ombre: false))
                  ], bonne: 0, explication: "Oui. Quand toutes les faces ont la même valeur, seul le contour dit que c'est un cube.")),
        PageCours(titre: "Le cube",
                  texte: "Construis le cube au trait léger. Pose la valeur moyenne sur les deux côtés, puis fonce celui qui est dans l'ombre. Termine par l'ombre portée.",
                  genre: .observation(Illustration("Un cube et son ombre portée", Dessins.cube(0.04, 0.3, 0.65)),
                                      aVerifier: "Plisse les yeux : vois-tu trois valeurs bien distinctes ? Les verticales sont-elles vraiment verticales ?")),
        PageCours(titre: "Sous la lampe", texte: "Éclaire un objet avec une seule lampe et dessine-le avec cinq valeurs au plus.",
                  genre: .creation(idees: ["Une boîte et une pomme", "Un tissu froissé", "Un livre entrouvert"]))
    ])
]
