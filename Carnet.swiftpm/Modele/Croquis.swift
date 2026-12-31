import Foundation

/// Modèles techniques enregistrés comme listes de points : l'iPad n'a aucun calcul à compiler.
enum Croquis {
    /// Une trace par ligne : une lettre pour l'encre, puis les coordonnées en quarts de point.
    static func lire(_ texte: String) -> [Trace] {
        var traces: [Trace] = []
        var encre: UInt8 = 0
        var nombres: [Int] = []
        var nombre = 0
        var enCours = false
        var negatif = false

        func finirNombre() {
            if enCours { nombres.append(negatif ? -nombre : nombre) }
            nombre = 0
            enCours = false
            negatif = false
        }
        func finirLigne() {
            finirNombre()
            if let trace = trace(encre, nombres) { traces.append(trace) }
            nombres.removeAll(keepingCapacity: true)
            encre = 0
        }
        for octet in texte.utf8 {
            switch octet {
            case 10: finirLigne()
            case 32: finirNombre()
            case 45: negatif = true
            case 48...57:
                nombre = nombre * 10 + Int(octet - 48)
                enCours = true
            default: encre = octet
            }
        }
        finirLigne()
        return traces
    }

    private static func trace(_ lettre: UInt8, _ nombres: [Int]) -> Trace? {
        var valeurs = nombres
        let encre: Encre
        switch lettre {
        case 116: encre = .trait
        case 99: encre = .contour
        case 104: encre = .hachure
        case 112: encre = .papier
        case 97: encre = .accent
        case 98: encre = .aplatAccent
        case 102: encre = .fantome
        case 108: encre = .construction
        case 103:
            guard !valeurs.isEmpty else { return nil }
            encre = .aplat(CGFloat(valeurs.removeFirst()) / 1000)
        default: return nil
        }
        var points: [CGPoint] = []
        var i = 0
        while i + 1 < valeurs.count {
            points.append(CGPoint(x: CGFloat(valeurs[i]) / 4, y: CGFloat(valeurs[i + 1]) / 4))
            i += 2
        }
        return points.isEmpty ? nil : Trace(forme: .ligne(points), encre: encre)
    }

    // Lus une seule fois, au premier affichage.
    static let monarque: [Trace] = lire(monarquePoints)
    static let grandDuc: [Trace] = lire(grandDucPoints)
    static let mannequin: [Trace] = lire(mannequinPoints)
    static let portraitOmbre: [Trace] = lire(portraitOmbrePoints)
    static let plume: [Trace] = lire(plumePoints)
    static let pommeDePin: [Trace] = lire(pommeDePinPoints)
    static let arbre: [Trace] = lire(arbrePoints)
    static let montgolfiere: [Trace] = lire(montgolfierePoints)
    static let moulin: [Trace] = lire(moulinPoints)
    static let solides: [Trace] = lire(solidesPoints)
    static let violon: [Trace] = lire(violonPoints)
    static let nef: [Trace] = lire(nefPoints)
    static let horlogerie: [Trace] = lire(horlogeriePoints)

    static func construction(_ id: String) -> [Trace]? {
        switch id {
        case "monarque": return lire(monarqueConstruction)
        case "grand-duc": return lire(grandDucConstruction)
        case "mannequin": return lire(mannequinConstruction)
        case "portrait-ombre": return lire(portraitOmbreConstruction)
        case "plume": return lire(plumeConstruction)
        case "pomme-de-pin": return lire(pommeDePinConstruction)
        case "arbre": return lire(arbreConstruction)
        case "montgolfiere": return lire(montgolfiereConstruction)
        case "moulin": return lire(moulinConstruction)
        case "solides": return lire(solidesConstruction)
        case "violon": return lire(violonConstruction)
        case "nef": return lire(nefConstruction)
        case "horlogerie": return lire(horlogerieConstruction)
        case "chibi": return lire(chibiConstruction)
        case "expressions": return lire(expressionsConstruction)
        case "heros": return lire(herosConstruction)
        case "regards": return lire(regardsConstruction)
        case "eleve": return lire(eleveConstruction)
        case "mecha": return lire(mechaConstruction)
        case "sabreuse": return lire(sabreuseConstruction)
        case "planche": return lire(plancheConstruction)
        case "graffiti": return lire(graffitiConstruction)
        case "chat-motifs": return lire(chatMotifsConstruction)
        case "vase-feuilles": return lire(vaseFeuillesConstruction)
        case "une-ligne": return lire(uneLigneConstruction)
        case "renard": return lire(renardConstruction)
        case "damier": return lire(damierConstruction)
        case "relief": return lire(reliefConstruction)
        case "tour": return lire(tourConstruction)
        case "escaliers": return lire(escaliersConstruction)
        default: return nil
        }
    }

    static func conseil(_ id: String) -> String? {
        switch id {
        case "monarque": return "Dessine d'abord le contour d'une aile, puis reporte ses largeurs de l'autre côté de l'axe. Pose les cellules claires avant de foncer les nervures."
        case "grand-duc": return "Pose le corps, un œuf, et la tête, un ovale large. Les yeux sont sur la même horizontale. Dessine les plumes rangée par rangée : ici, celles du haut recouvrent celles du bas."
        case "mannequin": return "Commence par la ligne des épaules et celle du bassin : elles donnent la pose. Ajoute les articulations, puis habille-les de volumes simples."
        case "portrait-ombre": return "Les yeux sont à mi-hauteur du crâne, séparés par la largeur d'un œil. Décide d'où vient la lumière, puis modèle le côté opposé avec des hachures croisées. Dessine les cheveux par masses, jamais un par un."
        case "plume": return "Une seule courbe pour la tige. Toutes les barbes partent en oblique vers la pointe, et leur longueur dessine le contour. Quelques fentes irrégulières la rendent naturelle."
        case "pomme-de-pin": return "Les écailles suivent des diagonales croisées. Elles sont larges au centre, étroites sur les bords et petites vers la pointe : elles tournent autour du volume."
        case "arbre": return "Une branche est toujours plus fine que celle qui la porte. Pars du tronc, divise, et recommence. Observe aussi la forme des vides entre les branches."
        case "montgolfiere": return "Trace l'axe vertical, puis la moitié gauche et la moitié droite. Les fuseaux se resserrent vers les bords et les bandes sont courbes : c'est ce qui donne le volume."
        case "moulin": return "Place l'axe de la tour, puis le croisement des ailes : elles sont à angle droit. Les tulipes proches sont plus grandes que les lointaines."
        case "solides": return "Une seule lumière, en haut à gauche. Chaque solide a un côté clair, un côté foncé et une ombre portée. Le cylindre et la boule passent en douceur du clair au foncé."
        case "violon": return "Travaille à partir de l'axe vertical et de trois largeurs : épaules, taille, hanches. Reporte chaque mesure des deux côtés. Les cordes sont tendues : trace-les d'un geste."
        case "nef": return "Un seul point de fuite, au centre du chœur. Construis la première arche, puis les suivantes, de plus en plus petites et serrées. Termine par les nervures et les ombres des bas-côtés."
        case "horlogerie": return "Trace les cercles et leurs centres, puis divise-les en parts égales avant de poser les dents. Là où deux roues se touchent, une dent tombe dans un creux."
        case "chaton": return "Fais un grand rond pour la tête et un petit corps dessous. Les yeux sont très gros, avec un petit rond blanc dedans."
        case "onigiri": return "Dessine un triangle aux coins tout ronds. Ajoute l'algue en bas, puis deux yeux et un grand sourire."
        case "chibi": return "La tête est presque aussi haute que tout le reste du corps ! Place les yeux bas et loin l'un de l'autre, puis ajoute un tout petit corps."
        case "expressions": return "Garde la même tête et change seulement les sourcils, les yeux et la bouche. Commence par la colère : les sourcils plongent vers le nez."
        case "heros": return "Les yeux se posent sous le milieu du crâne et le menton est étroit. Toutes les mèches partent du même point, en haut de la tête. Ombre un seul côté."
        case "regards": return "Trace d'abord la ligne des yeux. Entre deux yeux, laisse la place d'un œil. Garde les reflets blancs du même côté dans chaque paire."
        case "eleve": return "Dessine le crâne avant les cheveux : ils passent un peu au-dessus. Fais descendre les longues mèches d'un seul geste. Les petits traits du haut forment l'anneau de lumière."
        case "mecha": return "Travaille avec l'axe : chaque plaque a sa jumelle de l'autre côté. Construis de grands blocs, puis coupe leurs angles. Les valeurs foncées vont dans les creux."
        case "sabreuse": return "Une seule courbe va de la tête au pied arrière : c'est elle qui donne l'élan. Habille-la, puis fais partir l'écharpe et les cheveux dans le sens opposé au mouvement. Les lignes de vitesse en dernier."
        case "planche": return "Trace d'abord les cases : la plus grande pour le moment fort. Alterne plan large, gros plan et action. Les bulles sont vides : à toi d'écrire l'histoire."
        case "cailloux": return "Commence par le plus gros caillou, en bas. Pose les autres dessus, puis donne un motif à chacun."
        case "mobile": return "Trace le grand fil du milieu, puis les branches. Accroche une forme différente au bout de chaque fil."
        case "graffiti": return "Écris le mot en lettres fines, légèrement. Gonfle un contour tout autour, puis ajoute l'ombre toujours du même côté. Essaie ensuite avec ton prénom !"
        case "chat-motifs": return "Trace la silhouette, partage-la en zones, puis donne à chacune son motif. Alterne les motifs serrés et les motifs aérés."
        case "vase-feuilles": return "Pose deux grandes taches de couleur, puis dessine le vase et les feuilles par-dessus. Le trait ne suit pas les taches : c'est ce décalage qui est joli."
        case "une-ligne": return "Suis tout le chemin du doigt avant de commencer. Puis dessine sans lever le crayon et sans t'arrêter : un petit écart rend la ligne vivante."
        case "renard": return "Place les points importants, puis relie-les par des lignes droites. Deux facettes voisines ne doivent pas avoir le même gris."
        case "damier": return "Trace le cercle, puis les lignes : droites dehors, courbes dedans. Les cases rétrécissent vers le bord de la boule. Noircis une case sur deux."
        case "relief": return "Trace des lignes parallèles et régulières, puis épaissis-les seulement dans les ombres. Recule souvent : le visage apparaît de loin."
        case "tour": return "Place l'axe et la silhouette, puis marque les arêtes qui s'enroulent. Les étages suivent ensuite, chacun tourné un peu plus que le précédent."
        case "escaliers": return "Trois directions seulement : la verticale et deux obliques, sans point de fuite. Garde une valeur par orientation : dessus clair, côté gris, autre côté foncé."
        default: return nil
        }
    }
}
