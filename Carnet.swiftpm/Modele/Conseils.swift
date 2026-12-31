import Foundation

/// Conseils techniques et tracés de construction des modèles.
extension ModeleDessin {
    var conseil: String {
        if let precis = ModeleDessin.conseils[id] { return precis }
        switch niveau {
        case .petits: return "Regarde bien les formes. Commence par la plus grande !"
        case .enfants: return "Trace d'abord les grandes formes sans appuyer. Vérifie leur taille, puis ajoute les détails."
        case .grands: return "Construis en traits légers, contrôle les proportions, puis repasse les contours définitifs avant de hachurer."
        case .adultes: return "Mesure les proportions, mets en place les grandes masses, puis travaille du plus clair au plus foncé."
        }
    }

    private static let conseils: [String: String] = [
        "poisson-tropical": "Trace le corps, puis les nageoires. Les écailles sont décalées d'une rangée à l'autre, comme les tuiles d'un toit.",
        "pieuvre": "Trace d'abord une seule ligne souple pour chaque bras. Donne-lui ensuite son épaisseur : large près de la tête, fine au bout.",
        "paon": "Toutes les plumes partent du même point, au centre du corps. Trace ces rayons très légers, puis pose les plumes dessus.",
        "tyrannosaure": "Le dos est une grande courbe, de la tête à la queue. La queue équilibre la tête : elle est presque aussi longue que le corps.",
        "licorne": "La tête du cheval : un grand rond pour la joue, un petit pour le museau. Relie-les, puis ajoute la corne et la crinière mèche par mèche.",
        "galion": "Commence par la coque, puis les mâts bien verticaux. Les voiles sont gonflées : leurs bords sont tous courbes.",
        "elephant": "Deux masses : un grand ovale pour le corps, un rond pour la tête. La trompe s'affine et ses plis suivent son arrondi.",
        "requin": "Une longue goutte d'eau couchée. Place les nageoires en comparant leur position à celle de l'œil et de la queue.",
        "chien": "Deux ovales pour la poitrine et le bassin, un rond pour la tête. Vérifie le zigzag de la patte arrière.",
        "manga": "Les yeux sont grands et placés un peu sous le milieu. Dessine les mèches comme des pointes qui partent toutes du sommet du crâne.",
        "visage": "Ovale, ligne des yeux au milieu, axe vertical. Le bas du nez est à mi-chemin entre les yeux et le menton.",
        "velo": "Trace les deux roues de même taille, alignées sur le sol. Le cadre est fait de deux triangles.",
        "cheval": "Un grand rond pour la joue, un petit pour le museau, reliés par deux droites. L'œil est haut, tout près du front. Les mèches suivent le cou.",
        "loup": "Axe vertical d'abord : tout est symétrique. Le contour n'est jamais lisse, ce sont des touffes. Les traits de poil suivent la direction de la fourrure.",
        "dragon": "Commence par une ligne d'action en S, du museau au bout de la queue. Construis le volume autour, puis place l'aile : ses doigts partent tous du même poignet.",
        "astronaute": "Le casque est un cercle parfait, soigne-le. Les plis des manches sont courbes : ils entourent le bras. Laisse le reflet de la visière blanc.",
        "rose": "Dessine du centre vers l'extérieur. Chaque pétale est en partie caché par celui qui le précède. Les hachures suivent la courbure du pétale.",
        "immeubles": "Perspective à deux points de fuite, situés sur l'horizon, hors de la feuille. Toutes les horizontales d'une façade vont vers le même point. Les verticales restent verticales.",
        "oeil": "L'iris est un cercle, en partie couvert par la paupière. Les cils partent du bord en éventail. Garde le reflet tout blanc : il donne la vie.",
        "bouche": "La ligne centrale est la plus importante et la plus foncée. La lèvre du haut est dans l'ombre, celle du bas accroche la lumière.",
        "profil": "Compare les reculs : front, creux du nez, lèvres, menton. L'oreille est derrière le milieu de la tête, entre l'œil et le bas du nez.",
        "nature-morte": "Vérifie l'axe du vase et la symétrie de ses deux côtés. Une seule lumière : toutes les ombres vont du même côté.",
        "rue": "Un seul point de fuite, au bout de la rue. Toits, fenêtres et trottoirs y convergent. Les écarts se resserrent vers le fond.",
        "lion": "Place les yeux, le nez et la gueule sur un axe de symétrie. Construis la crinière en trois couches, de l'extérieur vers la face, en variant longueur et direction des mèches.",
        "nautile": "La spirale est logarithmique : chaque tour est trois fois plus grand que le précédent. Trace-la d'un geste avant les cloisons, qui s'espacent en proportion.",
        "main": "Commence par la paume, un pentagone, puis l'axe de chaque doigt. Les articulations s'alignent sur des arcs, pas sur des droites. Le majeur mesure presque la hauteur de la paume.",
        "crane": "Une sphère pour la voûte, un bloc pour la mâchoire. Les orbites sont à mi-hauteur. Croise les hachures dans les cavités pour les creuser.",
        "tournesol": "Le cœur forme des spirales dans les deux sens. Place-les légèrement avant les graines. Superpose deux couronnes de pétales, décalées l'une par rapport à l'autre.",
        "verre": "Toutes les ellipses partagent le même axe vertical et s'ouvrent à mesure qu'elles s'éloignent du regard. Le verre se dessine par ses reflets et ses contrastes, pas par son contour.",
        "rosace": "Compas et règle dans l'œil : cercles concentriques, puis douze rayons à 30 degrés. Construis une seule part, et répète-la avec régularité.",
        "montgolfiere": "Trace l'axe vertical, puis la moitié gauche et la moitié droite. Les fuseaux se resserrent vers les bords et les bandes sont courbes : c'est ce qui donne le volume.",
        "monarque": "Dessine d'abord le contour d'une aile, puis reporte ses largeurs de l'autre côté de l'axe. Pose les cellules claires avant de foncer les nervures.",
        "mannequin": "Commence par la ligne des épaules et celle du bassin : elles donnent la pose. Ajoute les articulations, puis habille-les de volumes simples.",
        "solides": "Une seule lumière, en haut à gauche. Chaque solide a un côté clair, un côté foncé et une ombre portée. Le cylindre et la boule passent en douceur du clair au foncé.",
        "moulin": "Place l'axe de la tour, puis le croisement des ailes : elles sont à angle droit. Les tulipes proches sont plus grandes que les lointaines.",
        "grand-duc": "Pose le corps, un œuf, et la tête, un ovale large. Les yeux sont sur la même horizontale. Dessine les plumes rangée par rangée : ici, celles du haut recouvrent celles du bas.",
        "portrait-ombre": "Les yeux sont à mi-hauteur du crâne, séparés par la largeur d'un œil. Décide d'où vient la lumière, puis modèle le côté opposé avec des hachures croisées. Dessine les cheveux par masses, jamais un par un.",
        "plume": "Une seule courbe pour la tige. Toutes les barbes partent en oblique vers la pointe, et leur longueur dessine le contour. Quelques fentes irrégulières la rendent naturelle.",
        "pomme-de-pin": "Les écailles suivent des diagonales croisées. Elles sont larges au centre, étroites sur les bords et petites vers la pointe : elles tournent autour du volume.",
        "arbre": "Une branche est toujours plus fine que celle qui la porte. Pars du tronc, divise, et recommence. Observe aussi la forme des vides entre les branches.",
        "violon": "Travaille à partir de l'axe vertical et de trois largeurs : épaules, taille, hanches. Reporte chaque mesure des deux côtés. Les cordes sont tendues : trace-les d'un geste.",
        "nef": "Un seul point de fuite, au centre du chœur. Construis la première arche, puis les suivantes, de plus en plus petites et serrées. Termine par les nervures et les ombres des bas-côtés.",
        "horlogerie": "Trace les cercles et leurs centres, puis divise-les en parts égales avant de poser les dents. Là où deux roues se touchent, une dent tombe dans un creux."
    ]

    /// Le modèle en gris très clair, avec ses lignes de construction. `nil` s'il n'y en a pas.
    var construction: Illustration? {
        guard let lignes = tracesConstruction else { return nil }
        let base = illustration.traces.filter { !$0.encre.estSurface && $0.encre != .hachure }
        return Illustration(titre + ", construction",
                            base.map { Trace(forme: $0.forme, encre: .fantome) } + lignes)
    }

    private var tracesConstruction: [Trace]? {
        func rayons(_ x: CGFloat, _ y: CGFloat, _ r: CGFloat, _ n: Int) -> [Trace] {
            (0..<n).flatMap { (i: Int) -> [Trace] in
                let a: CGFloat = CGFloat(i) / CGFloat(n) * 2 * CGFloat.pi
                return Trace.accents(.trait((x, y), (x + r * cos(a), y + r * sin(a))))
            }
        }
        let axeVertical = Trace.accents(.trait((500, 40), (500, 715)))
        switch id {
        case "poisson-tropical": return Trace.accents(.rond(440, 380, 290, 185), .trait((90, 385), (930, 385)))
        case "pieuvre": return axeVertical + Trace.accents(.rond(500, 210, 180, 155), .rond(500, 400, 95, 75),
            .souple((430, 400), (330, 420), (220, 380), (120, 300), (90, 200), (140, 150), (180, 190)), .souple((440, 420), (340, 480), (230, 490), (120, 460), (70, 540), (110, 600), (155, 570)))
        case "paon": return Trace.accents(Galerie.arc(500, 570, 430, 430, 0.5, 1), Galerie.arc(500, 570, 330, 330, 0.5, 1), Galerie.arc(500, 570, 235, 235, 0.5, 1), .rond(500, 610, 105, 100))
            + (0...8).flatMap { (i: Int) -> [Trace] in
                let a: CGFloat = CGFloat.pi * (1 + CGFloat(i) / 8)
                return Trace.accents(.trait((500, 570), (500 + 430 * cos(a), 570 + 430 * sin(a))))
            }
        case "tyrannosaure": return Trace.accents(.rond(240, 215, 120, 85), .rond(520, 400, 145, 110), .souple((240, 215), (380, 270), (520, 390), (720, 430), (950, 385)))
        case "elephant": return Trace.accents(.rond(620, 350, 225, 175), .rond(330, 280, 135, 130), .souple((235, 300), (215, 420), (190, 540), (95, 580)))
        case "requin": return Trace.accents(.rond(420, 375, 300, 105), .trait((90, 382), (930, 382)))
        case "chien": return Dessins.chienOvales
        case "visage", "manga": return axeVertical + Trace.accents(.rond(500, 390, 200, 285), .trait((280, 412), (720, 412)))
        case "licorne", "cheval": return Trace.accents(.rond(505, 320, 115, 115), .rond(290, 480, 60, 60), .trait((430, 230), (238, 455)), .trait((545, 428), (320, 532)), .souple((560, 160), (720, 330), (830, 600)))
        case "loup": return axeVertical + Trace.accents(.rond(500, 380, 205, 200), .rond(500, 540, 95, 85), .trait((280, 347), (720, 347)))
        case "dragon": return Trace.accents(.souple((90, 220), (270, 200), (350, 190), (410, 250), (405, 340), (430, 440), (530, 530), (660, 560), (790, 580), (880, 540), (900, 470), (850, 455)), .rond(490, 490, 105, 100), .rond(270, 210, 80, 60))
        case "astronaute": return axeVertical + Trace.accents(.rond(500, 215, 165, 160), .rectangle(365, 350, 270, 245))
        case "rose": return Trace.accents(.rond(500, 245, 190, 185), .rond(500, 245, 130, 125), .rond(500, 245, 75, 72), .souple((500, 430), (490, 480), (515, 600), (500, 735)))
        case "immeubles": return Trace.accents(.trait((20, 470), (980, 470)), .trait((500, 60), (40, 248.6)), .trait((500, 630), (40, 556.4)), .trait((500, 60), (960, 248.6)), .trait((500, 630), (960, 556.4)), .trait((500, 40), (500, 700)))
        case "rue": return Trace.accents(.trait((80, 60), (920, 740)), .trait((920, 60), (80, 740)), .trait((20, 400), (980, 400)), .rond(500, 400, 12, 12))
        case "oeil": return Trace.accents(.rond(500, 385, 128, 128), .rond(500, 385, 52, 52), .trait((150, 410), (850, 410)))
        case "profil": return Trace.accents(.rond(530, 290, 225, 225), .trait((250, 340), (760, 340)), .trait((250, 460), (760, 460)), .trait((300, 90), (300, 650)))
        case "nature-morte": return Trace.accents(.trait((360, 100), (360, 660)), .rectangle(215, 126, 290, 500), .rond(610, 535, 82, 78), .rond(745, 580, 78, 74))
        case "lion": return axeVertical + Trace.accents(.rond(500, 380, 185, 215), .rond(500, 380, 250, 250), .rond(500, 380, 330, 330), .trait((290, 338), (710, 338)), .rond(500, 520, 110, 75))
        case "main": return Trace.accents(.trait((390, 460), (440, 355), (600, 385), (640, 470), (600, 700), (410, 700), (390, 460)), .trait((420, 380), (380, 130)), .trait((485, 360), (484, 62)), .trait((560, 370), (592, 108)), .trait((620, 420), (700, 218)), .trait((400, 560), (190, 355)), .souple((365, 250), (480, 205), (605, 230), (690, 290)))
        case "crane": return axeVertical + Trace.accents(.rond(500, 270, 230, 212), .trait((365, 480), (400, 690), (600, 690), (635, 480)), .trait((260, 355), (740, 355)))
        case "nautile": return rayons(545, 385, 320, 8).filter { t in t.forme.points.allSatisfy { $0.y > 0 && $0.y < 750 } }
        case "tournesol": return Trace.accents(.rond(500, 270, 124, 124), .rond(500, 270, 240, 240)) + rayons(500, 270, 240, 12)
        case "verre": return axeVertical + Trace.accents(.rectangle(345, 71, 310, 361), .rond(500, 95, 128, 24), .rond(500, 235, 153, 30), .rond(500, 690, 135, 26))
        case "rosace": return Trace.accents(.rond(500, 375, 350, 350), .rond(500, 375, 262, 262), .rond(500, 375, 92, 92)) + rayons(500, 375, 350, 12)
        case "montgolfiere": return Trace.accents(.trait((470, 25), (470, 670)), .rond(470, 245, 215, 205), .trait((263, 300), (415, 520)), .trait((677, 300), (525, 520)))
        case "monarque": return axeVertical + Trace.accents(.trait((500, 370), (905, 60)), .trait((500, 370), (95, 60)), .trait((500, 400), (780, 660)), .trait((500, 400), (220, 660)), .trait((95, 60), (905, 60)), .trait((185, 520), (815, 520)))
        case "mannequin": return Trace.accents(.rond(506, 88, 46, 62), .trait((425, 205), (580, 205)), .trait((470, 425), (530, 425)), .souple((506, 88), (502, 205), (500, 348), (500, 425)),
            .trait((425, 205), (330, 270), (300, 160)), .trait((580, 205), (680, 255), (760, 175)), .trait((470, 425), (420, 535), (335, 615)), .trait((530, 425), (625, 510), (600, 645)))
        case "solides": return Trace.accents(.trait((725, 100), (725, 460)), .rond(725, 430, 110, 30), .trait((390, 110), (390, 420)), .rond(390, 385, 90, 26), .rond(780, 545, 100, 100), .trait((230, 415), (225, 575), (100, 615)), .trait((225, 575), (345, 600)))
        case "moulin": return Trace.accents(.trait((490, 40), (490, 690)), .rond(490, 238, 215, 215), .trait((294, 151), (686, 325)), .trait((577, 42), (403, 434)), .trait((405, 280), (360, 660)), .trait((575, 280), (620, 660)))
        case "grand-duc": return axeVertical + Trace.accents(.rond(500, 440, 180, 215), .rond(500, 225, 155, 122), .trait((345, 215), (655, 215)), .rond(428, 215, 74, 74), .rond(572, 215, 74, 74))
        case "portrait-ombre": return axeVertical + Trace.accents(.rond(500, 330, 155, 235), .trait((330, 326), (670, 326)), .trait((380, 436), (620, 436)), .trait((400, 498), (600, 498)))
        case "plume": return Trace.accents(.souple((130, 690), (230, 590), (380, 460), (540, 330), (700, 200), (850, 80)), .ovale(560, 325, 370, 95, angle: -0.68))
        case "pomme-de-pin": return axeVertical + Trace.accents(.souple(ferme: true, (500, 160), (610, 220), (650, 370), (610, 560), (500, 700), (390, 560), (350, 370), (390, 220)),
            .souple((390, 225), (520, 330), (640, 440)), .souple((355, 370), (480, 490), (590, 585)), .souple((610, 225), (480, 330), (360, 440)), .souple((645, 370), (520, 490), (410, 585)))
        case "arbre": return Trace.accents(.trait((490, 695), (492, 435)), .rond(500, 285, 330, 260), .trait((492, 435), (330, 215)), .trait((492, 435), (650, 215)))
        case "violon": return axeVertical + Trace.accents(.rond(500, 385, 112, 74), .rond(500, 635, 150, 89), .trait((420, 505), (580, 505)), .trait((378, 448), (622, 448)), .trait((364, 560), (636, 560)))
        case "nef": return rayons(500, 430, 300, 8) + Trace.accents(.trait((70, 715), (930, 715)), .trait((70, 300), (930, 300)), .trait((70, 300), (500, 430), (930, 300)), .trait((70, 715), (500, 430), (930, 715)))
        case "horlogerie": return Trace.accents(.rond(480, 375, 340, 340), .rond(385, 330, 150, 150), .rond(611.4, 247.4, 90, 90), .rond(629.6, 397.3, 60, 60), .trait((385, 330), (611.4, 247.4), (629.6, 397.3)))
        default: return nil
        }
    }
}
