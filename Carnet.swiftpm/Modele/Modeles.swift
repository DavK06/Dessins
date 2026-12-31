import Foundation

struct ModeleDessin: Identifiable {
    enum Theme: String, CaseIterable, Identifiable {
        case animaux, personnages, manga, nature, objets, contemporain
        var id: String { rawValue }
        var nom: String {
            switch self {
            case .animaux: return "Animaux"
            case .personnages: return "Personnages"
            case .manga: return "Manga"
            case .nature: return "Nature"
            case .objets: return "Objets et lieux"
            case .contemporain: return "Contemporain"
            }
        }
    }

    let id: String
    let titre: String
    let theme: Theme
    let niveau: Niveau
    /// Dessin calculé seulement quand on l'affiche.
    private let fabrique: () -> [Trace]

    init(_ id: String, _ titre: String, _ theme: Theme, _ niveau: Niveau, _ traces: @autoclosure @escaping () -> [Trace]) {
        self.id = id
        self.titre = titre
        self.theme = theme
        self.niveau = niveau
        fabrique = traces
    }

    /// Conseil et construction fournis avec un modèle ajouté.
    private(set) var ajout: ModeleAjoute?

    /// Préfixe à part : un modèle ajouté ne remplace jamais un modèle de l'application.
    init?(_ ajoute: ModeleAjoute) {
        guard let theme = Theme(rawValue: ajoute.theme), let niveau = Niveau(rawValue: ajoute.niveau) else { return nil }
        let traces = Croquis.lire(ajoute.points)
        self.init("ajout-" + ajoute.id, ajoute.titre, theme, niveau, traces)
        ajout = ajoute
    }

    var illustration: Illustration { Illustration(titre, fabrique()) }

    var nomFichier: String { "modele-" + id }

    static func pour(_ theme: Theme) -> [ModeleDessin] { (tous + Ajouts.modeles).filter { $0.theme == theme } }
    static let tous: [ModeleDessin] = [animaux, personnages, manga, nature, objets, contemporain].flatMap { $0 }

    private static func guide(_ lecon: Lecon) -> [Trace] { lecon.apercu.traces }

    /// Du plus simple au plus difficile.
    private static let animaux: [ModeleDessin] = [
        ModeleDessin("escargot", "L'escargot", .animaux, .petits, Galerie.escargot),
        ModeleDessin("ours", "L'ours", .animaux, .petits, Galerie.ours),
        ModeleDessin("coccinelle", "La coccinelle", .animaux, .petits, Galerie.coccinelle),
        ModeleDessin("poisson", "Le poisson", .animaux, .petits, guide(.poisson)),
        ModeleDessin("chenille", "La chenille", .animaux, .petits, Dessins.chenille),
        ModeleDessin("hibou", "Le hibou", .animaux, .petits, Galerie.hibou),
        ModeleDessin("tortue", "La tortue", .animaux, .petits, Galerie.tortue),
        ModeleDessin("lapin", "Le lapin", .animaux, .petits, Galerie.lapin),
        ModeleDessin("pingouin", "Le pingouin", .animaux, .petits, Galerie.pingouin),
        ModeleDessin("baleine", "La baleine", .animaux, .petits, Galerie.baleine),
        ModeleDessin("canard", "Le canard", .animaux, .petits, Galerie.canard),
        ModeleDessin("chat", "Le chat", .animaux, .petits, guide(.chat)),
        ModeleDessin("papillon", "Le papillon", .animaux, .petits, guide(.papillon)),
        ModeleDessin("oiseau", "L'oiseau", .animaux, .petits, Dessins.oiseau),
        ModeleDessin("herisson", "Le hérisson", .animaux, .enfants, Dessins.herisson),
        ModeleDessin("elephant", "L'éléphant", .animaux, .enfants, Galerie.elephant),
        ModeleDessin("requin", "Le requin", .animaux, .enfants, Galerie.requin),
        ModeleDessin("chien", "Le chien", .animaux, .enfants, Dessins.chien()),
        ModeleDessin("poisson-tropical", "Le poisson tropical", .animaux, .enfants, Galerie.poissonTropical),
        ModeleDessin("pieuvre", "La pieuvre", .animaux, .enfants, Galerie.pieuvre),
        ModeleDessin("paon", "Le paon", .animaux, .enfants, Galerie.paon),
        ModeleDessin("tyrannosaure", "Le tyrannosaure", .animaux, .enfants, Galerie.tyrannosaure),
        ModeleDessin("cheval", "Le cheval", .animaux, .grands, Galerie.cheval),
        ModeleDessin("loup", "Le loup", .animaux, .grands, Galerie.loup),
        ModeleDessin("lion", "Le lion", .animaux, .adultes, Galerie.lion),
        ModeleDessin("nautile", "Le nautile", .animaux, .adultes, Galerie.nautile),
        ModeleDessin("monarque", "Le papillon monarque", .animaux, .grands, Croquis.monarque),
        ModeleDessin("grand-duc", "Le hibou grand-duc", .animaux, .adultes, Croquis.grandDuc)
    ]

    private static let personnages: [ModeleDessin] = [
        ModeleDessin("fantome", "Le fantôme", .personnages, .petits, Galerie.fantome),
        ModeleDessin("bonhomme", "Le bonhomme", .personnages, .petits, Dessins.bonhomme()),
        ModeleDessin("neige", "Le bonhomme de neige", .personnages, .petits, Galerie.bonhommeDeNeige),
        ModeleDessin("robot", "Le robot", .personnages, .petits, Galerie.robot),
        ModeleDessin("pirate", "Le pirate", .personnages, .petits, Galerie.pirate),
        ModeleDessin("monstre", "Le monstre gentil", .personnages, .petits, Galerie.monstre),
        ModeleDessin("coureur", "Le coureur", .personnages, .petits, Dessins.coureur(mouvement: true)),
        ModeleDessin("visage", "Le visage de face", .personnages, .enfants, Dessins.visage()),
        ModeleDessin("oeil", "L'œil", .personnages, .grands, Galerie.oeil),
        ModeleDessin("bouche", "La bouche", .personnages, .grands, Galerie.bouche),
        ModeleDessin("profil", "Le profil", .personnages, .grands, Galerie.profil),
        ModeleDessin("licorne", "La licorne", .personnages, .enfants, Galerie.licorne),
        ModeleDessin("astronaute", "L'astronaute", .personnages, .grands, Galerie.astronaute),
        ModeleDessin("dragon", "Le dragon", .personnages, .grands, Galerie.dragon),
        ModeleDessin("main", "La main", .personnages, .adultes, Galerie.main),
        ModeleDessin("crane", "Le crâne", .personnages, .adultes, Galerie.crane),
        ModeleDessin("mannequin", "Le mannequin articulé", .personnages, .grands, Croquis.mannequin),
        ModeleDessin("portrait-ombre", "Le portrait ombré", .personnages, .adultes, Croquis.portraitOmbre)
    ]

    private static let nature: [ModeleDessin] = [
        ModeleDessin("soleil", "Le soleil", .nature, .petits, Galerie.soleil),
        ModeleDessin("arc-en-ciel", "L'arc-en-ciel", .nature, .petits, Galerie.arcEnCiel),
        ModeleDessin("champignon", "Le champignon", .nature, .petits, Galerie.champignon),
        ModeleDessin("fleur", "La fleur", .nature, .petits, guide(.fleur)),
        ModeleDessin("sapin", "Le sapin", .nature, .petits, Galerie.sapin),
        ModeleDessin("cactus", "Le cactus", .nature, .petits, Galerie.cactus),
        ModeleDessin("tulipe", "La tulipe", .nature, .petits, Galerie.tulipe),
        ModeleDessin("volcan", "Le volcan", .nature, .petits, Galerie.volcan),
        ModeleDessin("ile", "L'île au palmier", .nature, .enfants, Galerie.ile),
        ModeleDessin("feuille", "La feuille", .nature, .petits, Galerie.feuille),
        ModeleDessin("montagne", "La montagne et le lac", .nature, .enfants, guide(.montagne)),
        ModeleDessin("paysage", "L'arbre et la montagne", .nature, .enfants, Dessins.paysageCompose),
        ModeleDessin("rose", "La rose", .nature, .grands, Galerie.rose),
        ModeleDessin("tournesol", "Le tournesol", .nature, .adultes, Galerie.tournesol),
        ModeleDessin("plume", "La plume", .nature, .adultes, Croquis.plume),
        ModeleDessin("pomme-de-pin", "La pomme de pin", .nature, .adultes, Croquis.pommeDePin),
        ModeleDessin("arbre", "L'arbre en hiver", .nature, .adultes, Croquis.arbre)
    ]

    private static let objets: [ModeleDessin] = [
        ModeleDessin("glace", "La glace", .objets, .petits, Galerie.glace),
        ModeleDessin("bateau", "Le bateau", .objets, .petits, Galerie.bateau),
        ModeleDessin("voiture", "La voiture", .objets, .petits, Galerie.voiture),
        ModeleDessin("maison", "La maison", .objets, .petits, Dessins.maison),
        ModeleDessin("fusee", "La fusée", .objets, .petits, Galerie.fusee),
        ModeleDessin("gateau", "Le gâteau", .objets, .petits, Galerie.gateau),
        ModeleDessin("chateau", "Le château", .objets, .petits, Galerie.chateau),
        ModeleDessin("train", "Le train", .objets, .petits, Galerie.train),
        ModeleDessin("phare", "Le phare", .objets, .enfants, Galerie.phare),
        ModeleDessin("velo", "Le vélo", .objets, .enfants, Galerie.velo),
        ModeleDessin("boule", "La boule ombrée", .objets, .enfants, Dessins.boule(lumiereAGauche: true, hachuree: true)),
        ModeleDessin("tasse", "La tasse", .objets, .petits, guide(.tasse)),
        ModeleDessin("livre", "Le livre ouvert", .objets, .enfants, Galerie.livre),
        ModeleDessin("nature-morte", "Vase et fruits", .objets, .grands, Galerie.natureMorte),
        ModeleDessin("rue", "La rue en perspective", .objets, .grands, Galerie.rue),
        ModeleDessin("galion", "Le galion", .objets, .enfants, Galerie.galion),
        ModeleDessin("immeubles", "Les immeubles", .objets, .grands, Galerie.immeubles),
        ModeleDessin("verre", "Le verre à pied", .objets, .adultes, Galerie.verre),
        ModeleDessin("rosace", "La rosace", .objets, .adultes, Galerie.rosace),
        ModeleDessin("montgolfiere", "La montgolfière", .objets, .grands, Croquis.montgolfiere),
        ModeleDessin("moulin", "Le moulin à vent", .objets, .grands, Croquis.moulin),
        ModeleDessin("solides", "Les quatre solides", .objets, .grands, Croquis.solides),
        ModeleDessin("violon", "Le violon", .objets, .adultes, Croquis.violon),
        ModeleDessin("nef", "La nef gothique", .objets, .adultes, Croquis.nef),
        ModeleDessin("horlogerie", "Les rouages", .objets, .adultes, Croquis.horlogerie)
    ]

    private static let manga: [ModeleDessin] = [
        ModeleDessin("chaton", "Le chaton kawaii", .manga, .petits, Croquis.lire(Croquis.chatonPoints)),
        ModeleDessin("onigiri", "La boule de riz", .manga, .petits, Croquis.lire(Croquis.onigiriPoints)),
        ModeleDessin("manga", "Le visage manga", .manga, .enfants, Galerie.manga),
        ModeleDessin("chibi", "Le personnage chibi", .manga, .enfants, Croquis.lire(Croquis.chibiPoints)),
        ModeleDessin("expressions", "Quatre expressions", .manga, .enfants, Croquis.lire(Croquis.expressionsPoints)),
        ModeleDessin("heros", "Le héros aux cheveux en pointes", .manga, .grands, Croquis.lire(Croquis.herosPoints)),
        ModeleDessin("regards", "Six regards", .manga, .grands, Croquis.lire(Croquis.regardsPoints)),
        ModeleDessin("eleve", "L'élève aux cheveux longs", .manga, .grands, Croquis.lire(Croquis.elevePoints)),
        ModeleDessin("mecha", "Le robot géant", .manga, .adultes, Croquis.lire(Croquis.mechaPoints)),
        ModeleDessin("sabreuse", "La sabreuse en plein élan", .manga, .adultes, Croquis.lire(Croquis.sabreusePoints)),
        ModeleDessin("planche", "La planche de manga", .manga, .adultes, Croquis.lire(Croquis.planchePoints))
    ]

    private static let contemporain: [ModeleDessin] = [
        ModeleDessin("cailloux", "Les cailloux en équilibre", .contemporain, .petits, Croquis.lire(Croquis.caillouxPoints)),
        ModeleDessin("mobile", "Le mobile", .contemporain, .petits, Croquis.lire(Croquis.mobilePoints)),
        ModeleDessin("graffiti", "Le mot en lettres bulles", .contemporain, .enfants, Croquis.lire(Croquis.graffitiPoints)),
        ModeleDessin("chat-motifs", "Le chat à motifs", .contemporain, .enfants, Croquis.lire(Croquis.chatMotifsPoints)),
        ModeleDessin("vase-feuilles", "Le vase et les taches", .contemporain, .enfants, Croquis.lire(Croquis.vaseFeuillesPoints)),
        ModeleDessin("une-ligne", "Le profil d'une seule ligne", .contemporain, .grands, Croquis.lire(Croquis.uneLignePoints)),
        ModeleDessin("renard", "Le renard à facettes", .contemporain, .grands, Croquis.lire(Croquis.renardPoints)),
        ModeleDessin("damier", "Le damier qui gonfle", .contemporain, .grands, Croquis.lire(Croquis.damierPoints)),
        ModeleDessin("relief", "Le visage en lignes", .contemporain, .adultes, Croquis.lire(Croquis.reliefPoints)),
        ModeleDessin("tour", "La tour torsadée", .contemporain, .adultes, Croquis.lire(Croquis.tourPoints)),
        ModeleDessin("escaliers", "L'architecture imaginaire", .contemporain, .adultes, Croquis.lire(Croquis.escaliersPoints))
    ]
}
