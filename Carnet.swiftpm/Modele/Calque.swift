import Foundation

/// Les trois calques d'une feuille, du dessous vers le dessus.
enum Calque: Int, CaseIterable, Identifiable {
    case construction, couleur, trait

    var id: Int { rawValue }

    var nom: String {
        switch self {
        case .construction: return "Construction"
        case .couleur: return "Couleur"
        case .trait: return "Dessin"
        }
    }

    var explication: String {
        switch self {
        case .construction: return "Les formes légères du début, à cacher à la fin."
        case .couleur: return "Sous le dessin : la couleur ne recouvre pas les traits."
        case .trait: return "Les traits définitifs, au propre."
        }
    }

    /// La construction s'efface un peu dès qu'on dessine sur un autre calque.
    var opacite: Double { self == .construction ? 0.45 : 1 }
}

/// Ce que contient le fichier d'une feuille. Un calque vide a des données vides.
struct ContenuFeuille: Codable, Equatable {
    var calques: [Data]
    var visibles: [Bool]

    private static let entete = Data("CARNET-CALQUES-1\n".utf8)

    /// Une feuille sans calque garde le format des versions précédentes : le dessin PencilKit seul.
    func encoder() throws -> Data {
        let trait = Calque.trait.rawValue
        let autresVides = calques.indices.allSatisfy { $0 == trait || calques[$0].isEmpty }
        if autresVides && visibles[trait] { return calques[trait] }
        let encodeur = PropertyListEncoder()
        encodeur.outputFormat = .binary
        return ContenuFeuille.entete + (try encodeur.encode(self))
    }

    static func decoder(_ donnees: Data) throws -> ContenuFeuille {
        let nombre = Calque.allCases.count
        guard donnees.starts(with: entete) else {
            var calques = [Data](repeating: Data(), count: nombre)
            calques[Calque.trait.rawValue] = donnees
            return ContenuFeuille(calques: calques, visibles: [Bool](repeating: true, count: nombre))
        }
        let corps = Data(donnees.dropFirst(entete.count))
        let contenu = try PropertyListDecoder().decode(ContenuFeuille.self, from: corps)
        guard contenu.calques.count == nombre, contenu.visibles.count == nombre else {
            throw CocoaError(.fileReadCorruptFile)
        }
        return contenu
    }

    /// Calque à activer quand on cache le calque actif. `nil` si c'est le dernier visible.
    static func remplacant(de calque: Calque, visibles: [Bool]) -> Calque? {
        let ordre: [Calque] = [.trait, .construction, .couleur]
        return ordre.first { $0 != calque && visibles[$0.rawValue] }
    }
}
