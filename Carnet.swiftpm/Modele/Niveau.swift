import Foundation

enum Outil: String, CaseIterable, Identifiable {
    case crayon, craie, feutre, pinceau, marqueur, plume, stylo, estompe, lasso, gomme

    var id: String { rawValue }

    var nom: String {
        switch self {
        case .crayon: return "Crayon"
        case .craie: return "Craie grasse"
        case .feutre: return "Feutre"
        case .pinceau: return "Aquarelle"
        case .marqueur: return "Marqueur"
        case .plume: return "Plume"
        case .stylo: return "Stylo"
        case .estompe: return "Estompe"
        case .lasso: return "Lasso"
        case .gomme: return "Gomme"
        }
    }

    /// Nom du symbole SF Symbols.
    var symbole: String {
        switch self {
        case .crayon: return "pencil"
        case .craie: return "scribble.variable"
        case .feutre: return "pencil.tip"
        case .pinceau: return "paintbrush.pointed"
        case .marqueur: return "highlighter"
        case .plume: return "paintbrush"
        case .stylo: return "pencil.line"
        case .estompe: return "hand.draw"
        case .lasso: return "lasso"
        case .gomme: return "eraser"
        }
    }

    var utiliseCouleur: Bool { self != .gomme && self != .lasso && self != .estompe }
}

enum Niveau: String, Codable, CaseIterable, Identifiable {
    case petits, enfants, grands, adultes

    var id: String { rawValue }

    var nom: String {
        switch self {
        case .petits: return "3-5 ans"
        case .enfants: return "6-8 ans"
        case .grands: return "9-12 ans"
        case .adultes: return "Ados et adultes"
        }
    }

    /// Les outils apparaissent progressivement pour ne pas noyer les plus jeunes.
    var outils: [Outil] {
        switch self {
        case .petits: return [.craie, .feutre, .gomme]
        case .enfants: return [.crayon, .craie, .feutre, .pinceau, .gomme]
        case .grands: return [.crayon, .craie, .feutre, .pinceau, .marqueur, .plume, .estompe, .gomme]
        case .adultes: return Outil.allCases
        }
    }

    /// Écart moyen accepté dans les exercices, en unités de la page.
    var tolerance: CGFloat {
        switch self {
        case .petits: return 30
        case .enfants: return 20
        case .grands: return 13
        case .adultes: return 9
        }
    }

    var tailleBouton: CGFloat { self == .petits ? 72 : 52 }
    /// La règle arrive quand on construit des dessins.
    var avecRegle: Bool { self != .petits }
    /// Les calques restent cachés pour les plus jeunes.
    var avecCalques: Bool { self == .grands || self == .adultes }
    var litAutomatiquement: Bool { self == .petits }
}

struct Teinte: Identifiable, Equatable {
    let nom: String
    let hex: UInt32
    var id: UInt32 { hex }

    static let toutes: [Teinte] = [
        Teinte(nom: "Graphite", hex: 0x33302E),
        Teinte(nom: "Rouge", hex: 0xC8402F),
        Teinte(nom: "Orange", hex: 0xE58A2E),
        Teinte(nom: "Jaune", hex: 0xF0C93A),
        Teinte(nom: "Vert", hex: 0x4F8F4B),
        Teinte(nom: "Bleu", hex: 0x2F6DB0),
        Teinte(nom: "Violet", hex: 0x7A4E9E),
        Teinte(nom: "Rose", hex: 0xE58BA5),
        Teinte(nom: "Marron", hex: 0x855432),
        Teinte(nom: "Gris", hex: 0x9A9590)
    ]
}
