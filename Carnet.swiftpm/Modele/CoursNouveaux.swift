import Foundation

/// Cours de la version 1.0. Leurs dessins sont des listes de points (PointsCours-….swift).
enum CoursNouveaux {
    static let tous: [Cours] = [rayures, caractere, deuxFuites, main, calques, estompe, troisQuarts, matieres, pose]

    private static let rayures: Cours = {
        let page1: PageCours = PageCours(
            titre: "Plat ou rond ?",
            texte: "Ces deux ronds sont pareils. À gauche, les rayures sont droites : il reste plat. À droite, elles se courbent : il gonfle !",
            genre: .notion(Illustration("Un rond à rayures droites et un ballon à rayures courbes", Croquis.lire(Croquis.rayuresNotionCours), etiquettes: [Etiquette(texte: "plat", position: CGPoint(x: 270, y: 620)), Etiquette(texte: "rond", position: CGPoint(x: 730, y: 620))])))
        let page2: PageCours = PageCours(
            titre: "Le vrai ballon",
            texte: "Lequel roulerait ?",
            genre: .question([
                Illustration("Un rond aux rayures droites", Croquis.lire(Croquis.balleDroiteCours)),
                Illustration("Un ballon aux rayures courbes", Croquis.lire(Croquis.balleRondeCours))
            ], bonne: 1, explication: "Oui ! Ses rayures suivent la forme et se rejoignent vers le haut et vers le bas."))
        let page3: PageCours = PageCours(
            titre: "Le serpent",
            texte: "Dessine d'abord le chemin du serpent, puis les deux bords du corps. Ajoute des rayures qui se courbent toutes, comme des anneaux.",
            genre: .observation(Illustration("Un serpent rayé", Croquis.lire(Croquis.serpentCours)), aVerifier: "Tes rayures sont-elles courbées ? Le corps devient-il plus fin vers la queue ?"))
        let page4: PageCours = PageCours(
            titre: "À toi de gonfler",
            texte: "Dessine quelque chose de rond ou de long, puis fais-le gonfler avec des rayures courbes.",
            genre: .creation(idees: ["Une abeille", "Une montgolfière", "Des chaussettes rayées sur des jambes"]))
        return Cours(id: "rayures", niveau: .enfants, titre: "Les rayures magiques", sousTitre: "Rendre un dessin rond avec des lignes",
                     pages: [page1, page2, page3, page4])
    }()

    private static let caractere: Cours = {
        let page1: PageCours = PageCours(
            titre: "Les formes racontent",
            texte: "Un rond paraît doux et gentil. Un carré paraît solide. Un triangle, avec ses pointes, paraît rusé ou dangereux.",
            genre: .notion(Illustration("Trois personnages : un rond, un carré, un pointu", Croquis.lire(Croquis.troisCaracteresCours), etiquettes: [Etiquette(texte: "gentil", position: CGPoint(x: 170, y: 590)), Etiquette(texte: "costaud", position: CGPoint(x: 500, y: 590)), Etiquette(texte: "malin", position: CGPoint(x: 830, y: 590))])))
        let page2: PageCours = PageCours(
            titre: "Qui a l'air malin ?",
            texte: "Regarde la forme du corps avant le visage.",
            genre: .question([
                Illustration("Un personnage tout rond", Croquis.lire(Croquis.gentilCours)),
                Illustration("Un personnage tout en triangles", Croquis.lire(Croquis.malinCours)),
                Illustration("Un personnage carré", Croquis.lire(Croquis.costaudCours))
            ], bonne: 1, explication: "Oui ! Ses pointes et ses yeux en biais le trahissent."))
        let page3: PageCours = PageCours(
            titre: "Le costaud",
            texte: "Commence par le grand bloc du corps, plus large en haut. Ajoute une petite tête carrée, de gros bras et des jambes courtes.",
            genre: .observation(Illustration("Un personnage costaud fait de carrés", Croquis.lire(Croquis.costaudCours)), aVerifier: "Les épaules sont-elles plus larges que la taille ? La tête est-elle petite par rapport au corps ?"))
        let page4: PageCours = PageCours(
            titre: "Ton équipe",
            texte: "Invente un personnage. Choisis d'abord son caractère, puis sa forme.",
            genre: .creation(idees: ["Un super-héros tout rond", "Un robot timide", "Une sorcière très gentille : quelle forme choisir ?"]))
        return Cours(id: "caractere", niveau: .enfants, titre: "Le caractère d'un personnage", sousTitre: "Gentil, costaud ou malin : tout est dans la forme",
                     pages: [page1, page2, page3, page4])
    }()

    private static let deuxFuites: Cours = {
        let page1: PageCours = PageCours(
            titre: "Deux directions, deux points",
            texte: "Quand on voit le coin d'une boîte, ses lignes partent vers deux points posés sur l'horizon. Les arêtes debout, elles, restent verticales.",
            genre: .notion(Illustration("Une boîte et ses deux points de fuite", Croquis.lire(Croquis.boiteReperesCours), etiquettes: [Etiquette(texte: "horizon", position: CGPoint(x: 500, y: 290))])))
        let page2: PageCours = PageCours(
            titre: "De la boîte à la maison",
            texte: "Croise les diagonales de la façade : tu trouves son milieu. Monte à la verticale pour placer la pointe du toit. Le faîte file vers le point de droite.",
            genre: .notion(Illustration("La construction d'une maison vue d'angle", Croquis.lire(Croquis.maisonReperesCours))))
        let page3: PageCours = PageCours(
            titre: "Quelle boîte est juste ?",
            texte: "Prolonge les arêtes dans ta tête : se rapprochent-elles en s'éloignant ?",
            genre: .question([
                Illustration("Boîte dont les bords s'écartent au loin", Croquis.lire(Croquis.boiteFausseCours)),
                Illustration("Boîte dont les bords se rapprochent au loin", Croquis.lire(Croquis.boiteJusteCours))
            ], bonne: 1, explication: "Oui. Sur l'autre, les côtés grandissent en s'éloignant : c'est l'inverse de ce que voit l'œil."))
        let page4: PageCours = PageCours(
            titre: "La maison",
            texte: "Trace l'horizon et les deux points. Pose l'arête la plus proche, puis les quatre lignes de fuite. Ajoute le toit, puis la porte et les fenêtres, qui fuient elles aussi.",
            genre: .observation(Illustration("Une maison vue d'angle", Croquis.lire(Croquis.maisonAngleCours)), aVerifier: "Les murs sont-ils bien verticaux ? Le haut et le bas des fenêtres vont-ils vers les mêmes points que les murs ?"))
        let page5: PageCours = PageCours(
            titre: "Ton quartier",
            texte: "Garde les mêmes deux points et construis autre chose à côté.",
            genre: .creation(idees: ["Un immeuble avec beaucoup de fenêtres", "Un camion vu d'angle", "Un château fort"]))
        return Cours(id: "deux-fuites", niveau: .grands, titre: "La maison vue d'angle", sousTitre: "Deux points de fuite pour un vrai volume",
                     pages: [page1, page2, page3, page4, page5])
    }()

    private static let main: Cours = {
        let page1: PageCours = PageCours(
            titre: "La paume, puis l'éventail",
            texte: "La paume est un bloc, plus large en haut. Les doigts s'ouvrent en éventail et leurs bouts suivent une courbe. Le majeur, au milieu, est le plus long. Le pouce part du côté.",
            genre: .notion(Illustration("La construction d'une main ouverte", Croquis.lire(Croquis.mainReperesCours))))
        let page2: PageCours = PageCours(
            titre: "Trois morceaux par doigt",
            texte: "Chaque doigt a trois parties, de plus en plus courtes. Il ne se plie qu'aux articulations. Le pouce n'a que deux parties visibles.",
            genre: .notion(Illustration("Un doigt droit et un doigt plié, faits de cylindres", Croquis.lire(Croquis.phalangesCours))))
        let page3: PageCours = PageCours(
            titre: "Laquelle sonne juste ?",
            texte: "Compare la longueur des doigts.",
            genre: .question([
                Illustration("Main aux doigts de longueurs différentes", Croquis.lire(Croquis.mainJusteCours)),
                Illustration("Main aux quatre doigts égaux", Croquis.lire(Croquis.mainFausseCours))
            ], bonne: 0, explication: "Oui. Sur l'autre, l'index, le majeur, l'annulaire et l'auriculaire ont la même longueur : elle ressemble à un gant."))
        let page4: PageCours = PageCours(
            titre: "La main ouverte",
            texte: "Pose le bloc de la paume, puis une ligne pour chaque doigt. Marque la courbe des articulations, habille les lignes de cylindres, puis fais un seul contour.",
            genre: .observation(Illustration("Une main ouverte, vue côté paume", Croquis.lire(Croquis.mainJusteCours)), aVerifier: "Le majeur est-il le plus long ? Les plis des doigts suivent-ils une courbe d'un doigt à l'autre ?"))
        let page5: PageCours = PageCours(
            titre: "La tienne",
            texte: "Pose ta main libre devant toi et dessine-la. Change de geste et recommence.",
            genre: .creation(idees: ["Une main qui tient un crayon", "Un poing fermé", "Une main qui montre du doigt"]))
        return Cours(id: "main", niveau: .grands, titre: "Dessiner une main", sousTitre: "Une paume, un éventail, des cylindres",
                     pages: [page1, page2, page3, page4, page5])
    }()

    private static let calques: Cours = {
        let page1: PageCours = PageCours(
            titre: "Trois feuilles transparentes",
            texte: "Un calque est une feuille transparente. La construction est dessous, la couleur au milieu, le dessin au propre dessus. On peut changer l'une sans toucher aux autres.",
            genre: .notion(Illustration("Trois calques empilés", Croquis.lire(Croquis.pileCalquesCours), etiquettes: [Etiquette(texte: "Dessin", position: CGPoint(x: 810, y: 130)), Etiquette(texte: "Couleur", position: CGPoint(x: 810, y: 315)), Etiquette(texte: "Construction", position: CGPoint(x: 840, y: 500))])))
        let page2: PageCours = PageCours(
            titre: "Dans quel ordre ?",
            texte: "D'abord les grandes formes sur Construction. Ensuite les traits définitifs sur Dessin. Enfin la couleur, sur son calque, et on cache la construction.",
            genre: .notion(Illustration("Les étapes d'un toucan", Croquis.lire(Croquis.etapesCalquesCours), etiquettes: [Etiquette(texte: "1", position: CGPoint(x: 166, y: 540)), Etiquette(texte: "2", position: CGPoint(x: 497, y: 540)), Etiquette(texte: "3", position: CGPoint(x: 827, y: 540))])))
        let page3: PageCours = PageCours(
            titre: "Où va la couleur ?",
            texte: "Tu veux colorier sans recouvrir tes traits. Quel calque choisis-tu ?",
            genre: .question([
                Illustration("Le calque Construction, avec les grandes formes", Croquis.lire(Croquis.toucanFormesCours)),
                Illustration("Le calque Couleur, avec les aplats", Croquis.lire(Croquis.toucanCouleursCours)),
                Illustration("Le calque Dessin, avec les traits", Croquis.lire(Croquis.toucanTraitsCours))
            ], bonne: 1, explication: "Oui ! La couleur passe sous les traits. Si tu gommes la couleur, les traits ne bougent pas."))
        let page4: PageCours = PageCours(
            titre: "Le toucan",
            texte: "Ouvre Calques et choisis Construction : pose les ovales. Passe sur Dessin pour les traits, puis sur Couleur. Termine en cachant la construction avec l'œil. (Le bouton Calques est proposé à partir du niveau 9-12 ans.)",
            genre: .observation(Illustration("Un toucan sur une branche", Croquis.lire(Croquis.toucanCouleursCours), Croquis.lire(Croquis.toucanTraitsCours)), aVerifier: "Cache la construction : ton dessin tient-il tout seul ? Il manque peut-être un trait que tu croyais avoir fait."))
        let page5: PageCours = PageCours(
            titre: "Ton animal en trois calques",
            texte: "Même méthode, avec ton propre sujet.",
            genre: .creation(idees: ["Un perroquet de toutes les couleurs", "Un renard endormi", "Une créature inventée"]))
        return Cours(id: "calques", niveau: .grands, titre: "Dessiner avec les calques", sousTitre: "Construire, tracer, colorier sans rien abîmer",
                     pages: [page1, page2, page3, page4, page5])
    }()

    private static let troisQuarts: Cours = {
        let page1: PageCours = PageCours(
            titre: "L'axe devient une courbe",
            texte: "Pars d'une boule et d'une mâchoire. Quand la tête tourne, la ligne du milieu se déplace et se courbe sur le volume. Un aplat ovale marque la tempe.",
            genre: .notion(Illustration("Une tête tournée, faite d'une boule et d'une mâchoire", Croquis.lire(Croquis.craneTourneCours))))
        let page2: PageCours = PageCours(
            titre: "Tout suit les repères",
            texte: "Les yeux, la base du nez et la bouche se posent sur des courbes parallèles. Le côté éloigné est comprimé : l'œil y est plus étroit et touche presque le contour.",
            genre: .notion(Illustration("Les repères d'un visage de trois quarts", Croquis.lire(Croquis.troisReperesCours))))
        let page3: PageCours = PageCours(
            titre: "Quel visage tourne vraiment ?",
            texte: "Regarde où se trouvent les traits par rapport au contour de la tête.",
            genre: .question([
                Illustration("Traits du visage restés de face", Croquis.lire(Croquis.troisFauxCours)),
                Illustration("Traits du visage tournés avec la tête", Croquis.lire(Croquis.troisJusteCours))
            ], bonne: 1, explication: "Oui. Sur l'autre, la tête tourne mais les yeux, le nez et la bouche sont restés de face : c'est l'erreur la plus courante."))
        let page4: PageCours = PageCours(
            titre: "Le trois quarts",
            texte: "Boule, mâchoire, axe courbe, puis les lignes des yeux, du nez et de la bouche. Place les traits, puis l'oreille, en arrière de la mâchoire. Finis par une seule zone d'ombre.",
            genre: .observation(Illustration("Un visage de trois quarts", Croquis.lire(Croquis.troisJusteCours)), aVerifier: "L'œil éloigné est-il plus étroit ? L'oreille est-elle entre la ligne des sourcils et la base du nez ?"))
        let page5: PageCours = PageCours(
            titre: "Un modèle vivant",
            texte: "Demande à quelqu'un de regarder un peu sur le côté. Mesure d'abord la distance entre l'axe et chaque bord du visage.",
            genre: .creation(idees: ["Un proche qui lit", "Toi, avec deux miroirs", "Le même visage tourné de l'autre côté"]))
        return Cours(id: "trois-quarts", niveau: .adultes, titre: "Le visage de trois quarts", sousTitre: "Faire tourner une tête sans la déformer",
                     pages: [page1, page2, page3, page4, page5])
    }()

    private static let matieres: Cours = {
        let page1: PageCours = PageCours(
            titre: "Même boule, quatre matières",
            texte: "La matière se lit dans la façon dont les valeurs changent. Mat : passage doux. Métal : bandes nettes, du noir contre du blanc. Verre : presque vide, sombre au bord. Bois : veines qui suivent le volume.",
            genre: .notion(Illustration("Quatre boules : mate, en métal, en verre, en bois", Croquis.lire(Croquis.quatreMatieresCours), etiquettes: [Etiquette(texte: "mat", position: CGPoint(x: 255, y: 365)), Etiquette(texte: "métal", position: CGPoint(x: 735, y: 365)), Etiquette(texte: "verre", position: CGPoint(x: 255, y: 730)), Etiquette(texte: "bois", position: CGPoint(x: 735, y: 730))])))
        let page2: PageCours = PageCours(
            titre: "Laquelle est en métal ?",
            texte: "Cherche les contrastes les plus brusques.",
            genre: .question([
                Illustration("Boule mate, ombre progressive", Croquis.lire(Croquis.bouleMateCours)),
                Illustration("Boule en verre, bords sombres", Croquis.lire(Croquis.bouleVerreCours)),
                Illustration("Boule en métal, bandes nettes", Croquis.lire(Croquis.bouleMetalCours))
            ], bonne: 2, explication: "Oui. Le métal poli reflète ce qui l'entoure : l'horizon sombre touche directement une zone claire."))
        let page3: PageCours = PageCours(
            titre: "Métal et mat, côte à côte",
            texte: "Commence par les deux contours et les ombres portées. Sur le métal, délimite les bandes, puis remplis sans fondre. Sur la boule mate, monte la valeur par couches de hachures.",
            genre: .observation(Illustration("Une boule en métal et une boule mate", Croquis.lire(Croquis.deuxMatieresCours)), aVerifier: "As-tu gardé du blanc pur sur le métal ? Le passage de la boule mate est-il vraiment progressif ?"))
        let page4: PageCours = PageCours(
            titre: "Dans la cuisine",
            texte: "Pose deux objets de matières opposées sous la même lampe et compare leurs reflets.",
            genre: .creation(idees: ["Une cuillère et une pomme de terre", "Un verre d'eau et une serviette", "Une casserole et une planche à découper"]))
        return Cours(id: "matieres-lumiere", niveau: .adultes, titre: "Rendre les matières", sousTitre: "Mat, métal, verre et bois",
                     pages: [page1, page2, page3, page4])
    }()

    private static let pose: Cours = {
        let page1: PageCours = PageCours(
            titre: "Le contrapposto",
            texte: "Debout sur les deux jambes, épaules et bassin sont parallèles. Quand le poids passe sur une seule jambe, le bassin monte de ce côté et l'épaule descend : la colonne se courbe.",
            genre: .notion(Illustration("Deux poses avec les axes des épaules et du bassin", Croquis.lire(Croquis.posesReperesCours))))
        let page2: PageCours = PageCours(
            titre: "Qui porte son poids sur une jambe ?",
            texte: "Cherche la ligne des épaules, puis celle du bassin.",
            genre: .question([
                Illustration("Pose droite, épaules et bassin parallèles", Croquis.lire(Croquis.poseRaideCours)),
                Illustration("Pose déhanchée, axes opposés", Croquis.lire(Croquis.poseHancheCours))
            ], bonne: 1, explication: "Oui. Le pied qui porte se place sous la tête ; l'autre jambe est libre."))
        let page3: PageCours = PageCours(
            titre: "La pose déhanchée",
            texte: "Trace trois lignes : la colonne, les épaules, le bassin. Descends une verticale depuis la base du cou pour placer le pied porteur. Ajoute ensuite les volumes.",
            genre: .observation(Illustration("Un mannequin déhanché, une main sur la hanche", Croquis.lire(Croquis.poseHancheCours)), aVerifier: "Les épaules et le bassin penchent-ils en sens contraire ? Le pied porteur est-il à peu près sous la tête ?"))
        let page4: PageCours = PageCours(
            titre: "Poses rapides",
            texte: "Deux minutes par pose, sans gommer. Les trois lignes d'abord, toujours.",
            genre: .creation(idees: ["Quelqu'un qui attend le bus", "Quelqu'un qui porte un sac lourd", "Une statue"]))
        return Cours(id: "pose", niveau: .adultes, titre: "L'équilibre d'une pose", sousTitre: "Épaules et bassin en sens contraire",
                     pages: [page1, page2, page3, page4])
    }()

    private static let estompe: Cours = {
        let page1: PageCours = PageCours(
            titre: "Avant, après",
            texte: "Les hachures posent l'ombre. L'estompe les frotte et les mélange : le passage du clair au foncé devient doux. Une estompe est un petit rouleau de papier ; ici, c'est l'outil à la main.",
            genre: .notion(Illustration("Une boule hachurée et la même boule estompée", Croquis.lire(Croquis.avantApresCours), etiquettes: [Etiquette(texte: "hachures", position: CGPoint(x: 240, y: 610)), Etiquette(texte: "estompe", position: CGPoint(x: 710, y: 610))])))
        let page2: PageCours = PageCours(
            titre: "Laquelle est estompée ?",
            texte: "Cherche où finit l'ombre.",
            genre: .question([
                Illustration("Boule aux hachures visibles", Croquis.lire(Croquis.bouleHachureeCours)),
                Illustration("Boule à l'ombre fondue", Croquis.lire(Croquis.bouleFondueCours))
            ], bonne: 1, explication: "Oui : on ne voit plus où l'ombre commence. Les deux façons sont belles, à toi de choisir."))
        let page3: PageCours = PageCours(
            titre: "Deux boules douces",
            texte: "Prends le crayon et hachure les ombres en plusieurs couches. Choisis ensuite l'estompe et frotte en suivant la courbe, du foncé vers le clair. Garde le blanc de la lumière intact. (L'estompe est proposée à partir du niveau 9-12 ans.)",
            genre: .observation(Illustration("Deux boules aux ombres fondues", Croquis.lire(Croquis.deuxBoulesCours)), aVerifier: "As-tu gardé une zone toute blanche ? Si l'ombre est trop pâle, remets du crayon par-dessus et recommence."))
        let page4: PageCours = PageCours(
            titre: "Doux et net",
            texte: "Un dessin est plus vivant avec les deux : du flou dans les ombres, des traits nets devant.",
            genre: .creation(idees: ["Un nuage d'orage", "Un chat endormi au poil doux", "Un œuf dans un nid bien net"]))
        return Cours(id: "estompe", niveau: .grands, titre: "Fondre les ombres", sousTitre: "Passer du clair au foncé avec l'estompe",
                     pages: [page1, page2, page3, page4])
    }()
}
