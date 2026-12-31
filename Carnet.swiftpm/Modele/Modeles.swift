import Foundation

struct ModeleDessin: Identifiable {
    enum Theme: String, CaseIterable, Identifiable {
        case animaux, personnages, nature, objets
        var id: String { rawValue }
        var nom: String {
            switch self {
            case .animaux: return "Animaux"
            case .personnages: return "Personnages"
            case .nature: return "Nature"
            case .objets: return "Objets et lieux"
            }
        }
    }

    let id: String
    let titre: String
    let theme: Theme
    let niveau: Niveau
    let illustration: Illustration

    init(_ id: String, _ titre: String, _ theme: Theme, _ niveau: Niveau, _ traces: [Trace]) {
        self.id = id
        self.titre = titre
        self.theme = theme
        self.niveau = niveau
        illustration = Illustration(titre, traces)
    }

    var nomFichier: String { "modele-" + id }

    static func pour(_ theme: Theme) -> [ModeleDessin] { tous.filter { $0.theme == theme } }
    static let tous: [ModeleDessin] = animaux + personnages + nature + objets

    private static func guide(_ lecon: Lecon) -> [Trace] { lecon.apercu.traces }

    /// Du plus simple au plus difficile.
    private static let animaux: [ModeleDessin] = [
        ModeleDessin("escargot", "L'escargot", .animaux, .petits, Galerie.escargot),
        ModeleDessin("ours", "L'ours", .animaux, .petits, Galerie.ours),
        ModeleDessin("coccinelle", "La coccinelle", .animaux, .petits, Galerie.coccinelle),
        ModeleDessin("poisson", "Le poisson", .animaux, .petits, guide(.poisson)),
        ModeleDessin("chenille", "La chenille", .animaux, .petits, Dessins.chenille),
        ModeleDessin("hibou", "Le hibou", .animaux, .enfants, Galerie.hibou),
        ModeleDessin("tortue", "La tortue", .animaux, .enfants, Galerie.tortue),
        ModeleDessin("lapin", "Le lapin", .animaux, .enfants, Galerie.lapin),
        ModeleDessin("pingouin", "Le pingouin", .animaux, .enfants, Galerie.pingouin),
        ModeleDessin("baleine", "La baleine", .animaux, .enfants, Galerie.baleine),
        ModeleDessin("canard", "Le canard", .animaux, .enfants, Galerie.canard),
        ModeleDessin("chat", "Le chat", .animaux, .enfants, guide(.chat)),
        ModeleDessin("papillon", "Le papillon", .animaux, .enfants, guide(.papillon)),
        ModeleDessin("oiseau", "L'oiseau", .animaux, .enfants, Dessins.oiseau),
        ModeleDessin("herisson", "Le hérisson", .animaux, .enfants, Dessins.herisson),
        ModeleDessin("elephant", "L'éléphant", .animaux, .grands, Galerie.elephant),
        ModeleDessin("requin", "Le requin", .animaux, .grands, Galerie.requin),
        ModeleDessin("chien", "Le chien", .animaux, .grands, Dessins.chien())
    ]

    private static let personnages: [ModeleDessin] = [
        ModeleDessin("fantome", "Le fantôme", .personnages, .petits, Galerie.fantome),
        ModeleDessin("bonhomme", "Le bonhomme", .personnages, .petits, Dessins.bonhomme()),
        ModeleDessin("neige", "Le bonhomme de neige", .personnages, .petits, Galerie.bonhommeDeNeige),
        ModeleDessin("robot", "Le robot", .personnages, .enfants, Galerie.robot),
        ModeleDessin("pirate", "Le pirate", .personnages, .enfants, Galerie.pirate),
        ModeleDessin("monstre", "Le monstre gentil", .personnages, .enfants, Galerie.monstre),
        ModeleDessin("manga", "Le visage manga", .personnages, .grands, Galerie.manga),
        ModeleDessin("coureur", "Le coureur", .personnages, .grands, Dessins.coureur(mouvement: true)),
        ModeleDessin("visage", "Le visage de face", .personnages, .grands, Dessins.visage()),
        ModeleDessin("oeil", "L'œil", .personnages, .adultes, Galerie.oeil),
        ModeleDessin("bouche", "La bouche", .personnages, .adultes, Galerie.bouche),
        ModeleDessin("profil", "Le profil", .personnages, .adultes, Galerie.profil)
    ]

    private static let nature: [ModeleDessin] = [
        ModeleDessin("soleil", "Le soleil", .nature, .petits, Galerie.soleil),
        ModeleDessin("arc-en-ciel", "L'arc-en-ciel", .nature, .petits, Galerie.arcEnCiel),
        ModeleDessin("champignon", "Le champignon", .nature, .petits, Galerie.champignon),
        ModeleDessin("fleur", "La fleur", .nature, .petits, guide(.fleur)),
        ModeleDessin("sapin", "Le sapin", .nature, .petits, Galerie.sapin),
        ModeleDessin("cactus", "Le cactus", .nature, .enfants, Galerie.cactus),
        ModeleDessin("tulipe", "La tulipe", .nature, .enfants, Galerie.tulipe),
        ModeleDessin("volcan", "Le volcan", .nature, .enfants, Galerie.volcan),
        ModeleDessin("ile", "L'île au palmier", .nature, .grands, Galerie.ile),
        ModeleDessin("feuille", "La feuille", .nature, .grands, Galerie.feuille),
        ModeleDessin("montagne", "La montagne et le lac", .nature, .adultes, guide(.montagne)),
        ModeleDessin("paysage", "L'arbre et la montagne", .nature, .adultes, Dessins.paysageCompose)
    ]

    private static let objets: [ModeleDessin] = [
        ModeleDessin("glace", "La glace", .objets, .petits, Galerie.glace),
        ModeleDessin("bateau", "Le bateau", .objets, .petits, Galerie.bateau),
        ModeleDessin("voiture", "La voiture", .objets, .petits, Galerie.voiture),
        ModeleDessin("maison", "La maison", .objets, .petits, Dessins.maison),
        ModeleDessin("fusee", "La fusée", .objets, .enfants, Galerie.fusee),
        ModeleDessin("gateau", "Le gâteau", .objets, .enfants, Galerie.gateau),
        ModeleDessin("chateau", "Le château", .objets, .enfants, Galerie.chateau),
        ModeleDessin("train", "Le train", .objets, .enfants, Galerie.train),
        ModeleDessin("phare", "Le phare", .objets, .grands, Galerie.phare),
        ModeleDessin("velo", "Le vélo", .objets, .grands, Galerie.velo),
        ModeleDessin("boule", "La boule ombrée", .objets, .grands, Dessins.boule(lumiereAGauche: true, hachuree: true)),
        ModeleDessin("tasse", "La tasse", .objets, .adultes, guide(.tasse)),
        ModeleDessin("livre", "Le livre ouvert", .objets, .adultes, Galerie.livre),
        ModeleDessin("nature-morte", "Vase et fruits", .objets, .adultes, Galerie.natureMorte),
        ModeleDessin("rue", "La rue en perspective", .objets, .adultes, Galerie.rue)
    ]
}
