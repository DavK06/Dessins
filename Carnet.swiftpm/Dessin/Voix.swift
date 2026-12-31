import AVFoundation

/// Lit les consignes à voix haute, avec la voix française de l'iPad.
@MainActor
final class Voix {
    static let partagee = Voix()
    private let synthetiseur = AVSpeechSynthesizer()

    func lire(_ texte: String) {
        taire()
        let phrase = AVSpeechUtterance(string: texte)
        phrase.voice = AVSpeechSynthesisVoice(language: "fr-FR")
        phrase.rate = AVSpeechUtteranceDefaultSpeechRate * 0.9
        synthetiseur.speak(phrase)
    }

    func taire() {
        synthetiseur.stopSpeaking(at: .immediate)
    }
}
