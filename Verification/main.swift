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

if CommandLine.arguments.contains("svg") {
    func svg(_ formes: [Forme], _ y: Int) -> String {
        formes.map { f in
            "<polyline fill='none' stroke='#33302E' stroke-width='4' transform='translate(0,\(y))' points='"
                + f.points.map { "\($0.x),\($0.y)" }.joined(separator: " ") + "'/>"
        }.joined()
    }
    print("<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 1000 1500'><rect width='1000' height='1500' fill='#FFFDF7'/>"
        + svg(Lecon.chat.etapes.flatMap(\.formes), 0) + svg(ronds, 750) + "</svg>")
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

print(echecs == 0 ? "Tout est bon." : "\(echecs) échec(s).")
exit(echecs == 0 ? 0 : 1)
