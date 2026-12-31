import Foundation

/// Règles du clavier intégré pour écrire un prénom.
enum Saisie {
    static let longueurMax = 20
    static let rangees: [[String]] = [
        ["A", "Z", "E", "R", "T", "Y", "U", "I", "O", "P"],
        ["Q", "S", "D", "F", "G", "H", "J", "K", "L", "M"],
        ["W", "X", "C", "V", "B", "N", "É", "È", "Ë", "Ï"],
        ["Ç", "Ô", "Â", "Î", "-", "'"]
    ]

    /// Majuscule au début du prénom et après un espace ou un tiret, minuscule ailleurs.
    static func ajouter(_ touche: String, a texte: String) -> String {
        guard texte.count < longueurMax else { return texte }
        let debut = texte.isEmpty || texte.hasSuffix(" ") || texte.hasSuffix("-")
        if debut && [" ", "-", "'"].contains(touche) { return texte }
        return texte + (debut ? touche.uppercased() : touche.lowercased())
    }
}
