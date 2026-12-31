// Vérifie la logique des leçons sans iPad. Voir le README pour la commande.
// Avec l'argument « svg », affiche l'aperçu du chat et de l'exercice.
import Foundation

var echecs = 0
func verifier(_ nom: String, _ condition: Bool) {
    print(condition ? "ok     " : "ÉCHEC  ", nom)
    if !condition { echecs += 1 }
}

let ronds = Lecon.chat.ronds

/// Trait imitant une main : décalage constant, part du tour et pression réglables.
func geste(rond: Int, decalage: CGFloat = 0, part: CGFloat = 1,
           pression: (CGFloat) -> CGFloat = { _ in 0.5 }) -> [PointTrace] {
    guard case let .ellipse(c, rx, ry) = ronds[rond] else { fatalError() }
    return (0...200).map { i in
        let t = CGFloat(i) / 200, a = t * part * 2 * .pi
        return PointTrace(position: CGPoint(x: c.x + (rx + decalage) * cos(a), y: c.y + (ry + decalage) * sin(a)),
                          pression: pression(t))
    }
}
func conseil(_ t: [PointTrace], _ n: Niveau = .enfants) -> Bilan.Conseil? {
    Evaluation.evaluer(t, ronds: ronds, tolerance: n.tolerance)?.conseil
}

func illustrations(_ page: PageCours) -> [Illustration] {
    switch page.genre {
    case let .notion(i): return [i]
    case let .question(choix, _, _): return choix
    case let .observation(i, _): return [i]
    case .creation: return []
    }
}

// Planche de toutes les illustrations, une ligne par cours.
if CommandLine.arguments.contains("svg") {
    var sortie = ""
    var lignes: [[Illustration]] = Cours.tous.map { $0.pages.flatMap(illustrations) }
    var galerie: [Illustration] = ModeleDessin.tous.map(\.illustration)
    if CommandLine.arguments.contains("construction") { lignes = []; galerie = ModeleDessin.tous.compactMap(\.construction) }
    else if CommandLine.arguments.contains("modeles") { lignes = [] } else { galerie = Lecon.toutes.map(\.apercu) }
    for debut in stride(from: 0, to: galerie.count, by: 6) {
        lignes.append(Array(galerie[debut..<min(debut + 6, galerie.count)]))
    }
    for (ligne, images) in lignes.enumerated() {
        for (colonne, image) in images.enumerated() {
            sortie += "<g transform='translate(\(colonne * 1040),\(ligne * 790))'><rect width='1000' height='750' fill='#FFFDF7'/>"
            for t in image.traces {
                let points = t.forme.points.map { "\($0.x),\($0.y)" }.joined(separator: " ")
                let style: String
                switch t.encre {
                case .trait: style = "fill='none' stroke='#33302E' stroke-width='6'"
                case .contour: style = "fill='none' stroke='#33302E' stroke-width='12'"
                case .construction: style = "fill='none' stroke='#33302E' stroke-opacity='.3' stroke-width='4'"
                case .accent: style = "fill='none' stroke='#A94A2C' stroke-width='6'"
                case .fantome: style = "fill='none' stroke='#33302E' stroke-opacity='.18' stroke-width='4'"
                case .hachure: style = "fill='none' stroke='#33302E' stroke-width='3'"
                case let .aplat(v): style = "fill='#33302E' fill-opacity='\(v)'"
                case .aplatAccent: style = "fill='#A94A2C' fill-opacity='.3'"
                case .papier: style = "fill='#FFFDF7'"
                }
                sortie += "<polyline \(style) points='\(points)'/>"
            }
            for e in image.etiquettes {
                sortie += "<text x='\(e.position.x)' y='\(e.position.y + 10)' font-size='34' text-anchor='middle'>\(e.texte)</text>"
            }
            sortie += "</g>"
        }
    }
    print("<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 6240 \(lignes.count * 790)'>\(sortie)</svg>")
    exit(0)
}

for i in ronds.indices {
    let b = Evaluation.evaluer(geste(rond: i), ronds: ronds, tolerance: 9)
    verifier("rond \(i) parfait : reconnu et réussi", b == Bilan(cible: i, conseil: .reussi))
}
verifier("aucun point : aucun bilan", conseil([]) == nil)
verifier("simple point : trop court", conseil([PointTrace(position: CGPoint(x: 210, y: 265), pression: 0.5)]) == .tropCourt)
verifier("trois quarts de tour : aller au bout", conseil(geste(rond: 0, part: 0.75)) == .allerAuBout)
verifier("trait éloigné : ralentir", conseil(geste(rond: 0, decalage: 40)) == .ralentir)
verifier("écart de 15 : accepté à 6-8 ans", conseil(geste(rond: 0, decalage: 15)) == .reussi)
verifier("écart de 15 : à reprendre pour un adulte", conseil(geste(rond: 0, decalage: 15), .adultes) == .ralentir)
verifier("pression irrégulière : signalée", conseil(geste(rond: 0) { 0.5 + 0.45 * sin($0 * 20) }) == .pressionReguliere)
verifier("pose et levée du stylet : ignorées", conseil(geste(rond: 0) { $0 < 0.1 || $0 > 0.9 ? 0.05 : 0.5 }) == .reussi)
verifier("doigt, pression nulle : pas pénalisé", conseil(geste(rond: 0) { _ in 0 }) == .reussi)

let cadre = CGRect(origin: .zero, size: Page.taille)
verifier("tous les modèles tiennent dans la page",
         Lecon.toutes.flatMap { $0.etapes.flatMap(\.formes) + $0.ronds }.flatMap(\.points).allSatisfy(cadre.contains))
verifier("chaque niveau a une gomme, sans doublon",
         Niveau.allCases.allSatisfy { $0.outils.contains(.gomme) && Set($0.outils).count == $0.outils.count })

for n in Niveau.allCases {
    verifier("\(n.nom) : cours et deux dessins guidés",
             Cours.pour(n).count == [.petits: 4, .enfants: 6, .grands: 8, .adultes: 7][n] && Lecon.toutes.filter { $0.niveau == n }.count == 2)
}
verifier("identifiants de cours uniques", Set(Cours.tous.map(\.id)).count == Cours.tous.count)
for cours in Cours.tous {
    var notion = false, question = false, observation = false
    for page in cours.pages {
        switch page.genre {
        case .notion: notion = true
        case let .question(choix, bonne, _): question = choix.count > 1 && choix.indices.contains(bonne)
        case .observation: observation = true
        case .creation: break
        }
    }
    var creation = false
    if case let .creation(idees)? = cours.pages.last?.genre { creation = !idees.isEmpty }
    let dansLaPage = cours.pages.flatMap(illustrations).flatMap(\.traces).flatMap(\.forme.points).allSatisfy(cadre.contains)
    verifier("cours « \(cours.titre) » complet et dans la page", notion && question && observation && creation && dansLaPage)
}

let modele = Cours.tous[0].couverture!
let petit = CGRect(x: 100, y: 200, width: modele.cadre.width / 2, height: modele.cadre.height / 2)
let ajuste = modele.ajustee(sur: petit).cadre
verifier("comparaison : modèle ramené sur un dessin plus petit et décalé",
         abs(ajuste.minX - petit.minX) < 0.01 && abs(ajuste.maxY - petit.maxY) < 0.01)
let etire = modele.ajustee(sur: CGRect(x: 0, y: 0, width: 400, height: 100)).cadre
verifier("comparaison : proportions du modèle conservées",
         abs(etire.width / etire.height - modele.cadre.width / modele.cadre.height) < 0.01)
verifier("comparaison : un simple point ne casse rien",
         modele.ajustee(sur: CGRect(x: 5, y: 5, width: 0, height: 0)).cadre == modele.cadre)

for lecon in Lecon.toutes {
    let tousReussis = lecon.ronds.indices.allSatisfy { i in
        let trait = lecon.ronds[i].points.map { PointTrace(position: $0, pression: 0.5) }
        return Evaluation.evaluer(trait, ronds: lecon.ronds, tolerance: 9) == Bilan(cible: i, conseil: .reussi)
    }
    verifier("dessin guidé « \(lecon.titre) » : ronds reconnus, étapes numérotées",
             tousReussis && lecon.etapes.map(\.id) == Array(lecon.etapes.indices))
}
verifier("identifiants de dessins guidés uniques", Set(Lecon.toutes.map(\.id)).count == Lecon.toutes.count)

func ecrire(_ touches: [String]) -> String { touches.reduce("") { Saisie.ajouter($1, a: $0) } }
verifier("clavier : majuscule initiale", ecrire(["L", "É", "A"]) == "Léa")
verifier("clavier : prénom composé", ecrire(["J", "E", "A", "N", "-", "L", "O", "U"]) == "Jean-Lou")
verifier("clavier : pas d'espace au début", ecrire([" ", "T", "O", "M"]) == "Tom")
verifier("clavier : longueur limitée", ecrire(Array(repeating: "A", count: 50)).count == Saisie.longueurMax)
verifier("clavier : toutes les lettres",
         Set("ABCDEFGHIJKLMNOPQRSTUVWXYZ".map(String.init)).isSubset(of: Set(Saisie.rangees.flatMap { $0 })))

for modele in ModeleDessin.tous {
    let points = modele.illustration.traces.flatMap(\.forme.points)
    if !points.allSatisfy(cadre.contains) || modele.illustration.cadre.width < 200 {
        verifier("modèle « \(modele.titre) » dans la page (\(modele.illustration.cadre))", false)
    }
}
for modele in ModeleDessin.tous {
    if let points = modele.construction?.traces.flatMap(\.forme.points), !points.allSatisfy(cadre.contains) {
        verifier("construction de « \(modele.titre) » dans la page", false)
    }
}
verifier("\(ModeleDessin.tous.count) modèles, identifiants uniques", Set(ModeleDessin.tous.map(\.id)).count == ModeleDessin.tous.count)
verifier("des modèles pour chaque niveau", Niveau.allCases.allSatisfy { n in ModeleDessin.tous.filter { $0.niveau == n }.count >= 7 })
verifier("manga et contemporain : au moins deux modèles par niveau", [ModeleDessin.Theme.manga, .contemporain].allSatisfy { t in
    Niveau.allCases.allSatisfy { n in ModeleDessin.pour(t).filter { $0.niveau == n }.count >= 2 } })
verifier("nouveaux modèles : un conseil chacun, une construction dès 6 ans", (ModeleDessin.pour(.manga) + ModeleDessin.pour(.contemporain)).filter { $0.id != "manga" }.allSatisfy {
    Croquis.conseil($0.id) != nil && ($0.niveau == .petits || $0.construction?.traces.isEmpty == false) })
verifier("un dessin de modèle garde son titre dans le carnet", Rangement.titre("modele-hibou--copie") == "Le hibou")

// Rangement des profils et des dessins, dans un dossier temporaire.
do {
    let gestionnaire = FileManager.default
    let racine = gestionnaire.temporaryDirectory.appendingPathComponent("carnet-" + UUID().uuidString)
    try gestionnaire.createDirectory(at: racine, withIntermediateDirectories: true)
    defer { try? gestionnaire.removeItem(at: racine) }
    let rangement = Rangement(racine: racine)
    let lea = Profil(prenom: "Léa", niveau: .petits, couleur: 1)
    let tom = Profil(prenom: "Tom", niveau: .grands, couleur: 2, coursTermines: ["visage"])

    verifier("aucun profil au départ", rangement.lireProfils().isEmpty)
    try rangement.ecrireProfils([lea, tom])
    verifier("profils relus à l'identique", rangement.lireProfils() == [lea, tom])

    for nom in ["chat", "feuille-libre", "cours-visage-3"] {
        try Data("x".utf8).write(to: racine.appendingPathComponent(nom + ".drawing"))
    }
    try rangement.adopterAnciensDessins(pour: lea)
    verifier("anciens dessins repris, avec leur titre",
             Set(rangement.dessins(de: lea).map(\.titre)) == ["Le chat", "Feuille libre", "Construis un visage · Le visage"])
    verifier("carnets séparés", rangement.dessins(de: tom).isEmpty)

    let chat = rangement.fichier("chat", de: lea)
    try Rangement.archiver(chat)
    try gestionnaire.removeItem(at: chat)
    let gardes = rangement.dessins(de: lea)
    verifier("garder et recommencer : la copie reste, avec son titre",
             gardes.count == 3 && gardes.contains { $0.titre == "Le chat" })
    try Rangement.archiver(gardes.first { $0.titre == "Le chat" }!.fichier)
    verifier("copie d'une copie : titre conservé",
             rangement.dessins(de: lea).filter { $0.titre == "Le chat" }.count == 2)
    verifier("deux feuilles libres distinctes",
             rangement.nouvelleFeuille(de: lea) != rangement.nouvelleFeuille(de: lea))

    // Estompe
    let passage = Frottement(stride(from: CGFloat(100), through: 300, by: 5).map { CGPoint(x: $0, y: 200) }, rayon: 28)
    verifier("estompe : forte au centre, douce au bord, nulle ailleurs",
             passage.force(en: CGPoint(x: 200, y: 200)) > 0.9 && passage.force(en: CGPoint(x: 200, y: 214)) < 0.7
             && passage.force(en: CGPoint(x: 200, y: 214)) > 0.3 && passage.force(en: CGPoint(x: 200, y: 229)) == 0
             && passage.force(en: CGPoint(x: 500, y: 200)) == 0)
    verifier("estompe : un geste vide ne touche rien", Frottement([], rayon: 28).force(en: .zero) == 0)
    var large: CGFloat = 4, opaque: CGFloat = 1
    for _ in 0..<50 { large = Frottement.largeur(large, force: 1); opaque = Frottement.opacite(opaque, force: 1) }
    verifier("estompe : cinquante passages gardent le trait visible", large == 40 && abs(opaque - 0.12) < 0.001)
    verifier("estompe : ne rétrécit ni ne renforce un trait", Frottement.largeur(60, force: 1) == 60 && Frottement.opacite(0.05, force: 1) == 0.05)
    let debutEstompe = Date()
    let long = Frottement((0..<4000).map { CGPoint(x: 500 + 300 * cos(CGFloat($0) / 9), y: 375 + 200 * sin(CGFloat($0) / 13)) }, rayon: 46)
    var somme: CGFloat = 0
    for i in 0..<20_000 { somme += long.force(en: CGPoint(x: CGFloat(i % 1000), y: CGFloat(i / 27))) }
    let dureeEstompe = Date().timeIntervalSince(debutEstompe)
    print("estompe, 20 000 points très frottés : \(Int(dureeEstompe * 1000)) ms")
    verifier("estompe : rapide sur un dessin chargé", somme > 0 && dureeEstompe < 1.5)
    verifier("règle dès 6 ans, estompe dès 9 ans", Niveau.allCases.filter(\.avecRegle) == [.enfants, .grands, .adultes]
             && Niveau.allCases.filter { $0.outils.contains(.estompe) } == [.grands, .adultes])

    // Calques
    let ancien = Data("dessin PencilKit".utf8)
    var contenu = try ContenuFeuille.decoder(ancien)
    verifier("ancien dessin : lu sur le calque Dessin", contenu.calques == [Data(), Data(), ancien] && contenu.visibles == [true, true, true])
    verifier("dessin sans calque : fichier inchangé", try contenu.encoder() == ancien)
    contenu.calques[Calque.construction.rawValue] = Data([0, 1, 2, 255])
    contenu.visibles[Calque.construction.rawValue] = false
    verifier("calques relus à l'identique", try ContenuFeuille.decoder(contenu.encoder()) == contenu)
    var cache = try ContenuFeuille.decoder(ancien)
    cache.visibles[Calque.trait.rawValue] = false
    verifier("dessin caché : reste caché", try ContenuFeuille.decoder(cache.encoder()) == cache)
    let coupe = try contenu.encoder().dropLast(12)
    verifier("fichier de calques abîmé : signalé", (try? ContenuFeuille.decoder(Data(coupe))) == nil)
    verifier("cacher le calque actif : un autre prend le relais",
             ContenuFeuille.remplacant(de: .construction, visibles: [true, true, true]) == .trait
             && ContenuFeuille.remplacant(de: .trait, visibles: [false, true, true]) == .couleur
             && ContenuFeuille.remplacant(de: .trait, visibles: [false, false, true]) == nil)
    verifier("calques réservés aux 9 ans et plus", Niveau.allCases.filter(\.avecCalques) == [.grands, .adultes])

    // Sauvegarde complète, puis restauration dans une application vide.
    let dossier = racine.appendingPathComponent("Fichiers")
    let neuve = Rangement(racine: racine.appendingPathComponent("neuve"))
    try gestionnaire.createDirectory(at: dossier, withIntermediateDirectories: true)
    try gestionnaire.createDirectory(at: neuve.racine, withIntermediateDirectories: true)
    let jour = Date(timeIntervalSince1970: 1_800_000_000)
    verifier("dossier vide : rien à restaurer", try !Sauvegarde.restaurerDerniere(de: dossier, dans: neuve))
    try Sauvegarde.ecrire(neuve, dans: dossier)
    verifier("application vide : aucune sauvegarde écrite", try Sauvegarde.fichiers(dans: dossier).isEmpty)
    try Sauvegarde.ecrire(rangement, dans: dossier, date: jour)
    verifier("restauration trouvée", try Sauvegarde.restaurerDerniere(de: dossier, dans: neuve))
    verifier("profils et dessins retrouvés", neuve.lireProfils() == rangement.lireProfils()
             && neuve.dessins(de: lea).map(\.titre).sorted() == rangement.dessins(de: lea).map(\.titre).sorted())
    let nombre = neuve.dessins(de: lea).count
    _ = try Sauvegarde.restaurerDerniere(de: dossier, dans: neuve)
    verifier("restaurer deux fois ne crée pas de doublon", neuve.dessins(de: lea).count == nombre)
    let modifie = neuve.dessins(de: lea).first { $0.titre == "Feuille libre" }!.fichier
    try Data("version plus récente".utf8).write(to: modifie)
    _ = try Sauvegarde.restaurerDerniere(de: dossier, dans: neuve)
    _ = try Sauvegarde.restaurerDerniere(de: dossier, dans: neuve)
    verifier("dessin modifié depuis : les deux versions sont gardées",
             try neuve.dessins(de: lea).count == nombre + 1 && Data(contentsOf: modifie) == Data("version plus récente".utf8))
    for i in 1...14 { try Sauvegarde.ecrire(rangement, dans: dossier, date: jour.addingTimeInterval(Double(i) * 86_400)) }
    verifier("dix jours conservés", try Sauvegarde.fichiers(dans: dossier).count == Sauvegarde.conservees)
    try Data("abîmé".utf8).write(to: try Sauvegarde.fichiers(dans: dossier)[0])
    verifier("dernière sauvegarde abîmée : on prend la précédente", try Sauvegarde.restaurerDerniere(de: dossier, dans: neuve))

    // Modèles ajoutés
    let bon = ModeleAjoute(id: "essai", titre: "L'essai", theme: "animaux", niveau: "grands", conseil: "Regarde.",
                           points: "t 400 400 2000 400 2000 2000", construction: "a 400 400 2000 2000")
    func paquet(_ m: [ModeleAjoute], version: Int = 1) throws -> Data { try JSONEncoder().encode(PaquetModeles(version: version, modeles: m)) }
    func refus(_ d: Data) -> PaquetModeles.Erreur? { do { _ = try PaquetModeles.lire(d); return nil } catch { return error as? PaquetModeles.Erreur } }
    verifier("fichier de modèles : lu", try PaquetModeles.lire(paquet([bon])) == [bon])
    verifier("autre fichier, sauvegarde ou texte : refusé", try refus(Data("bonjour".utf8)) == .autreFichier
             && refus(Data(contentsOf: Sauvegarde.fichiers(dans: dossier)[1])) == .autreFichier)
    verifier("fichier plus récent que l'application : signalé", try refus(paquet([bon], version: 2)) == .tropRecent)
    var mauvais: [ModeleAjoute] = []
    for change in [{ $0.points = "t 99999999999999999999999 4" }, { $0.points = "t 40000 40 80 80" }, { $0.points = "" }, { $0.id = "../profils" }, { $0.id = "a--b" },
                   { $0.theme = "inconnu" }, { $0.niveau = "bebe" }, { $0.titre = "" }, { $0.construction = "t 9999 -900" }] as [(inout ModeleAjoute) -> Void] { var m = bon; change(&m); mauvais.append(m) }
    verifier("modèle abîmé ou dangereux : refusé en entier", try mauvais.allSatisfy { try refus(paquet([bon, $0])) == .abime })
    var corrige = bon
    corrige.titre = "L'essai corrigé"
    let reunis = Ajouts.reunir([bon], [corrige])
    verifier("même modèle reçu deux fois : remplacé, pas doublé", reunis == [corrige])
    try rangement.ecrireAjouts(reunis)
    Ajouts.charger(rangement.lireAjouts())
    let ajoute = ModeleDessin.pour(.animaux).last!
    verifier("modèle ajouté : dans la bibliothèque, avec conseil et construction", ajoute.titre == "L'essai corrigé" && ajoute.conseil == "Regarde."
             && ajoute.construction != nil && !ajoute.illustration.traces.isEmpty)
    verifier("dessin d'un modèle ajouté : titré dans le carnet", Rangement.titre(ajoute.nomFichier) == "L'essai corrigé")
    let autreDossier = racine.appendingPathComponent("Fichiers2"), autre = Rangement(racine: racine.appendingPathComponent("autre"))
    for d in [autreDossier, autre.racine] { try gestionnaire.createDirectory(at: d, withIntermediateDirectories: true) }
    try Sauvegarde.ecrire(rangement, dans: autreDossier)
    for _ in 0..<2 { _ = try Sauvegarde.restaurerDerniere(de: autreDossier, dans: autre) }
    verifier("modèles ajoutés : retrouvés après une mise à jour", autre.lireAjouts() == [corrige])
    var vieille = try JSONSerialization.jsonObject(with: Data(contentsOf: Sauvegarde.fichiers(dans: autreDossier)[0])) as! [String: Any]
    vieille["modeles"] = nil
    let relue = try JSONDecoder().decode(Sauvegarde.self, from: JSONSerialization.data(withJSONObject: vieille))
    verifier("sauvegarde d'une ancienne version : toujours lisible", relue.modeles == nil && !relue.profils.isEmpty)
    Ajouts.charger([])

    // Envies
    let envie = Envie(id: Envie.reference(sauf: []), profil: lea.id, sujet: Envie.nettoyer("  un château \n fort  "), niveau: .grands)
    verifier("envie : sur une ligne", envie.sujet == "un château fort" && Envie.nettoyer(" \n ").isEmpty
             && Envie.nettoyer(String(repeating: "a", count: 500)).count == Envie.longueurMax)
    let demande = Envie.demande([envie])
    verifier("demande : sujet, âge et référence, sans prénom", demande.contains("- un château fort (\(Niveau.grands.nom)) [\(envie.id)]") && !demande.contains(lea.prenom))
    try rangement.ecrireEnvies([envie])
    try Sauvegarde.ecrire(rangement, dans: autreDossier)
    for _ in 0..<2 { _ = try Sauvegarde.restaurerDerniere(de: autreDossier, dans: autre) }
    verifier("envies : retrouvées après une mise à jour, sans doublon", autre.lireEnvies() == [envie])
    vieille["envies"] = nil
    verifier("sauvegarde de la 1.3 : toujours lisible", try JSONDecoder().decode(Sauvegarde.self, from: JSONSerialization.data(withJSONObject: vieille)).envies == nil)
    var reponse = bon
    reponse.envie = envie.id
    verifier("fichier reçu : garde la référence de l'envie", try PaquetModeles.lire(paquet([reponse]))[0].envie == envie.id)
    verifier("clavier de secours : phrase", ["U", "N", " ", "C", "H", "A", "T"].reduce("") { Saisie.ajouter($1, a: $0, phrase: true) } == "Un chat")
    let envoye = URL(fileURLWithPath: "Paquets/Modeles-1-axolotl-et-carpe.json")
    verifier("fichier envoyé : accepté par l'application", try PaquetModeles.lire(Data(contentsOf: envoye)).count == 2)

    try Data("y".utf8).write(to: racine.appendingPathComponent("profils.json"))
    let relus = rangement.lireProfils()
    let restants = try gestionnaire.contentsOfDirectory(atPath: racine.path)
    verifier("liste illisible : mise de côté, pas écrasée",
             relus.isEmpty && restants.contains { $0.hasPrefix("profils-illisible") })
    try rangement.supprimerDossier(de: lea)
    verifier("profil supprimé : ses dessins aussi", rangement.dessins(de: lea).isEmpty)
} catch {
    verifier("rangement sans erreur : \(error)", false)
}

print(echecs == 0 ? "Tout est bon." : "\(echecs) échec(s).")
exit(echecs == 0 ? 0 : 1)
