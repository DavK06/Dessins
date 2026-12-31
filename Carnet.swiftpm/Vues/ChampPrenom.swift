import SwiftUI
import UIKit

/// Champ de texte qui ouvre toujours le clavier de l'iPad, même touché avec le Pencil.
/// Par défaut, le Pencil y déclenche l'écriture manuscrite et le clavier peut rester fermé.
struct ChampPrenom: UIViewRepresentable {
    @Binding var texte: String
    var invite = "Prénom"
    /// Une phrase plutôt qu'un prénom : majuscule au début et correction automatique.
    var phrase = false
    /// Chaque changement de valeur redemande l'ouverture du clavier.
    let demande: Int
    /// Appelé si le clavier de l'iPad reste fermé malgré plusieurs essais.
    let clavierAbsent: () -> Void

    func makeCoordinator() -> Coordinateur { Coordinateur() }

    func makeUIView(context: Context) -> ChampAvecClavier {
        _ = SuiviClavier.partage // Commence à écouter avant la première ouverture.
        let champ = ChampAvecClavier(frame: .zero)
        champ.placeholder = invite
        champ.font = UIFont.preferredFont(forTextStyle: .title1)
        champ.textColor = UIColor(hex: 0x33302E)
        champ.autocapitalizationType = phrase ? .sentences : .words
        champ.autocorrectionType = phrase ? .default : .no
        champ.returnKeyType = .done
        champ.clearButtonMode = .whileEditing
        champ.accessibilityLabel = phrase ? "Dessin souhaité" : "Prénom"
        champ.delegate = context.coordinator
        champ.clavierAbsent = clavierAbsent
        champ.demande = demande
        champ.addInteraction(UIScribbleInteraction(delegate: context.coordinator))
        let liaison = $texte
        champ.addAction(UIAction { [weak champ] _ in
            liaison.wrappedValue = champ?.text ?? ""
        }, for: .editingChanged)
        return champ
    }

    func updateUIView(_ champ: ChampAvecClavier, context: Context) {
        if champ.text != texte { champ.text = texte }
        if champ.demande != demande {
            champ.demande = demande
            champ.ouvrirClavier()
        }
    }

    final class Coordinateur: NSObject, UITextFieldDelegate, UIScribbleInteractionDelegate {
        func scribbleInteraction(_ interaction: UIScribbleInteraction, shouldBeginAt location: CGPoint) -> Bool {
            false
        }

        func textFieldShouldReturn(_ textField: UITextField) -> Bool {
            textField.resignFirstResponder()
            return true
        }
    }
}

/// Ouvre le clavier dès que le champ est affiché, en insistant si besoin.
final class ChampAvecClavier: UITextField {
    var clavierAbsent: (() -> Void)?
    var demande = 0
    private var ouverture: Task<Void, Never>?

    override func didMoveToWindow() {
        super.didMoveToWindow()
        if window == nil { ouverture?.cancel() } else { ouvrirClavier() }
    }

    func ouvrirClavier() {
        ouverture?.cancel()
        ouverture = Task { [weak self] in
            let texteInitial = self?.text
            for _ in 0..<2 {
                // Laisse l'écran finir de s'ouvrir, sinon le clavier peut être refusé.
                try? await Task.sleep(for: .milliseconds(500))
                guard let self, !Task.isCancelled, self.window != nil else { return }
                if SuiviClavier.partage.visible { return }
                // Un champ déjà actif ne rouvre pas le clavier : il faut le quitter d'abord.
                if self.isFirstResponder { self.resignFirstResponder() }
                self.becomeFirstResponder()
                try? await Task.sleep(for: .milliseconds(800))
                if Task.isCancelled || SuiviClavier.partage.visible { return }
            }
            guard let self, self.window != nil, self.text == texteInitial else { return }
            self.clavierAbsent?()
        }
    }
}

/// Sait si le clavier complet de l'iPad est affiché, et pas seulement sa petite barre.
@MainActor
final class SuiviClavier {
    static let partage = SuiviClavier()
    private(set) var visible = false

    private init() {
        let centre = NotificationCenter.default
        _ = centre.addObserver(forName: UIResponder.keyboardDidShowNotification, object: nil, queue: .main) { note in
            let cadre = note.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect
            let hauteur: CGFloat = cadre?.height ?? 0
            MainActor.assumeIsolated { SuiviClavier.partage.visible = hauteur > 150 }
        }
        _ = centre.addObserver(forName: UIResponder.keyboardDidHideNotification, object: nil, queue: .main) { _ in
            MainActor.assumeIsolated { SuiviClavier.partage.visible = false }
        }
    }
}
