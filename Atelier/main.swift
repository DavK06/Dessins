import Foundation

// Transforme les modèles techniques en listes de points pour l'application.
// Usage : generer <dossier Modele>
func texte(_ traces: [Trace]) -> String {
    func points(_ f: Forme) -> String {
        var sortie: [(Int, Int)] = []
        for p in f.points {
            let q = (Int((p.x * 4).rounded()), Int((p.y * 4).rounded()))
            if let d = sortie.last, d == q { continue }
            // Points alignés : seul le dernier est utile.
            if sortie.count > 1 {
                let a = sortie[sortie.count - 2], b = sortie[sortie.count - 1]
                let croix = (b.0 - a.0) * (q.1 - a.1) - (b.1 - a.1) * (q.0 - a.0)
                let sens = (b.0 - a.0) * (q.0 - b.0) + (b.1 - a.1) * (q.1 - b.1)
                if croix == 0 && sens > 0 { sortie.removeLast() }
            }
            sortie.append(q)
        }
        return sortie.map { "\($0.0) \($0.1)" }.joined(separator: " ")
    }
    return traces.map { t in
        switch t.encre {
        case .trait: return "t " + points(t.forme)
        case .contour: return "c " + points(t.forme)
        case .hachure: return "h " + points(t.forme)
        case .construction: return "l " + points(t.forme)
        case .fantome: return "f " + points(t.forme)
        case .aplatAccent: return "b " + points(t.forme)
        case .papier: return "p " + points(t.forme)
        case .accent: return "a " + points(t.forme)
        case let .aplat(v): return "g \(Int((v * 1000).rounded())) " + points(t.forme)
        }
    }.joined(separator: "\n")
}

let modeles: [(String, String, [Trace])] = [
    ("monarque", "monarque", Galerie.monarque),
    ("grand-duc", "grandDuc", Galerie.grandDuc),
    ("mannequin", "mannequin", Galerie.mannequin),
    ("portrait-ombre", "portraitOmbre", Galerie.portraitOmbre),
    ("plume", "plume", Galerie.plume),
    ("pomme-de-pin", "pommeDePin", Galerie.pommeDePin),
    ("arbre", "arbre", Galerie.arbre),
    ("montgolfiere", "montgolfiere", Galerie.montgolfiere),
    ("moulin", "moulin", Galerie.moulin),
    ("solides", "solides", Galerie.solides),
    ("violon", "violon", Galerie.violon),
    ("nef", "nef", Galerie.nef),
    ("horlogerie", "horlogerie", Galerie.horlogerie),
    ("chaton", "chaton", Manga.chaton), ("onigiri", "onigiri", Manga.onigiri), ("chibi", "chibi", Manga.chibi),
    ("expressions", "expressions", Manga.expressions), ("heros", "heros", Manga.heros), ("regards", "regards", Manga.regards),
    ("eleve", "eleve", Manga.eleve), ("mecha", "mecha", Manga.mecha), ("sabreuse", "sabreuse", Manga.sabreuse), ("planche", "planche", Manga.planche),
    ("cailloux", "cailloux", Contemporain.cailloux), ("mobile", "mobile", Contemporain.mobile), ("graffiti", "graffiti", Contemporain.graffiti),
    ("chat-motifs", "chatMotifs", Contemporain.chatMotifs), ("vase-feuilles", "vaseFeuilles", Contemporain.vaseFeuilles), ("une-ligne", "uneLigne", Contemporain.uneLigne),
    ("renard", "renard", Contemporain.renard), ("damier", "damier", Contemporain.damier), ("relief", "relief", Contemporain.relief), ("tour", "tour", Contemporain.tour), ("escaliers", "escaliers", Contemporain.escaliers),
]
// Les 13 premiers modèles gardent leurs points d'origine, déjà validés sur l'iPad.
for (rang, (id, nom, bruts)) in modeles.enumerated() {
    let traces = rang < 13 ? bruts : bruts.map { Trace(forme: .ligne(DessinsCours.alleger($0.forme.points)), encre: $0.encre) }
    var fichier = "// Fichier produit par Atelier/main.swift : ne pas modifier à la main.\nextension Croquis {\n"
    fichier += "    static let \(nom)Points = \"\"\"\n\(texte(traces))\n\"\"\"\n\n"
    fichier += "    static let \(nom)Construction = \"\"\"\n\(texte(constructionAtelier(id)))\n\"\"\"\n}\n"
    let url = URL(fileURLWithPath: CommandLine.arguments[1]).appendingPathComponent("Points-\(id).swift")
    try fichier.write(to: url, atomically: true, encoding: .utf8)
}

// Dessins des cours : un fichier par cours.
let dessinsCours = Dictionary(uniqueKeysWithValues: DessinsCours.tous)
for (cours, noms) in DessinsCours.fichiers {
    var fichier = "// Fichier produit par Atelier/main.swift : ne pas modifier à la main.\nextension Croquis {\n"
    for nom in noms {
        let traces = dessinsCours[nom]!.map { Trace(forme: .ligne(DessinsCours.alleger($0.forme.points)), encre: $0.encre) }
        fichier += "    static let \(nom)Cours = \"\"\"\n\(texte(traces))\n\"\"\"\n"
    }
    let url = URL(fileURLWithPath: CommandLine.arguments[1]).appendingPathComponent("PointsCours-\(cours).swift")
    try (fichier + "}\n").write(to: url, atomically: true, encoding: .utf8)
}

// Fichiers de modèles envoyés à part, rangés dans Paquets/.
if CommandLine.arguments.count > 2 {
    let codeur = JSONEncoder()
    codeur.outputFormatting = [.sortedKeys]
    let url = URL(fileURLWithPath: CommandLine.arguments[2]).appendingPathComponent("Modeles-1-axolotl-et-carpe.json")
    try codeur.encode(PaquetModeles(modeles: Demandes.premier)).write(to: url, options: .atomic)
}
