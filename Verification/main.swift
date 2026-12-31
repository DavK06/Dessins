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
    for (ligne, cours) in Cours.tous.enumerated() {
        for (colonne, image) in cours.pages.flatMap(illustrations).enumerated() {
            sortie += "<g transform='translate(\(colonne * 1040),\(ligne * 790))'><rect width='1000' height='750' fill='#FFFDF7'/>"
            for t in image.traces {
                let points = t.forme.points.map { "\($0.x),\($0.y)" }.joined(separator: " ")
                let style: String
                switch t.encre {
                case .trait: style = "fill='none' stroke='#33302E' stroke-width='6'"
                case .contour: style = "fill='none' stroke='#33302E' stroke-width='12'"
                case .construction: style = "fill='none' stroke='#33302E' stroke-opacity='.3' stroke-width='4'"
                case .accent: style = "fill='none' stroke='#A94A2C' stroke-width='6'"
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
    print("<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 6240 \(Cours.tous.count * 790)'>\(sortie)</svg>")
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
         (Lecon.chat.etapes.flatMap(\.formes) + ronds).flatMap(\.points).allSatisfy(cadre.contains))
verifier("chaque niveau a une gomme, sans doublon",
         Niveau.allCases.allSatisfy { $0.outils.contains(.gomme) && Set($0.outils).count == $0.outils.count })

for n in Niveau.allCases {
    verifier("\(n.nom) : trois cours", Cours.pour(n).count == 3)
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

print(echecs == 0 ? "Tout est bon." : "\(echecs) échec(s).")
exit(echecs == 0 ? 0 : 1)
