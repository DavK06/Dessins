import Foundation

struct PointTrace {
    var position: CGPoint
    var pression: CGFloat
}

struct Bilan: Equatable {
    enum Conseil: Equatable {
        case tropCourt, allerAuBout, ralentir, pressionReguliere, reussi
    }

    /// Indice du rond visé dans l'exercice.
    let cible: Int
    let conseil: Conseil

    var reussi: Bool { conseil == .reussi }

    var message: String {
        switch conseil {
        case .tropCourt:
            return "Pose ton crayon sur un rond et fais-en tout le tour."
        case .allerAuBout:
            return "Bon départ ! Continue jusqu'à rejoindre le début du trait."
        case .ralentir:
            return "Presque ! Va plus doucement et garde les yeux sur le modèle."
        case .pressionReguliere:
            return "Très joli rond ! Essaie maintenant d'appuyer pareil tout du long."
        case .reussi:
            return "Bravo, ton rond est bien fermé et bien régulier !"
        }
    }
}

enum Evaluation {
    static let secteurs = 24

    /// Compare un trait aux ronds de l'exercice et choisit un seul conseil, le plus utile.
    static func evaluer(_ trait: [PointTrace], ronds: [Forme], tolerance: CGFloat) -> Bilan? {
        guard !trait.isEmpty else { return nil }
        let n = CGFloat(trait.count)

        // Le rond visé est celui dont le contour est le plus proche du trait.
        var choix: (indice: Int, centre: CGPoint, rx: CGFloat, ry: CGFloat, ecart: CGFloat)?
        for (i, forme) in ronds.enumerated() {
            guard case let .ellipse(c, rx, ry) = forme else { continue }
            let contour = forme.points
            let ecart = trait.reduce(CGFloat(0)) {
                $0 + Geometrie.distance($1.position, a: contour)
            } / n
            if choix == nil || ecart < choix!.ecart { choix = (i, c, rx, ry, ecart) }
        }
        guard let cible = choix else { return nil }

        // Part du tour réellement parcourue.
        var visites = Set<Int>()
        for p in trait {
            let a = atan2((p.position.y - cible.centre.y) / cible.ry,
                          (p.position.x - cible.centre.x) / cible.rx)
            let part = (a + .pi) / (2 * .pi)
            visites.insert(min(secteurs - 1, Int(part * CGFloat(secteurs))))
        }
        let couverture = CGFloat(visites.count) / CGFloat(secteurs)

        let conseil: Bilan.Conseil
        if couverture < 0.3 {
            conseil = .tropCourt
        } else if cible.ecart > tolerance {
            conseil = .ralentir
        } else if couverture < 0.95 {
            conseil = .allerAuBout
        } else if variationPression(trait) > 0.35 {
            conseil = .pressionReguliere
        } else {
            conseil = .reussi
        }
        return Bilan(cible: cible.indice, conseil: conseil)
    }

    /// Écart-type relatif de la pression, sans le début ni la fin du trait
    /// où l'on pose et lève naturellement le stylet.
    static func variationPression(_ trait: [PointTrace]) -> CGFloat {
        let marge = trait.count / 8
        let milieu = trait.dropFirst(marge).dropLast(marge).map(\.pression)
        guard milieu.count > 2 else { return 0 }
        let moyenne = milieu.reduce(0, +) / CGFloat(milieu.count)
        guard moyenne > 0 else { return 0 }
        let variance = milieu.reduce(CGFloat(0)) { $0 + ($1 - moyenne) * ($1 - moyenne) } / CGFloat(milieu.count)
        return variance.squareRoot() / moyenne
    }
}
