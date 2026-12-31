import SwiftUI
import UIKit

/// Champ de texte qui ouvre toujours le clavier de l'iPad, même touché avec le Pencil.
/// Par défaut, le Pencil y déclenche l'écriture manuscrite et le clavier peut rester fermé.
struct ChampPrenom: UIViewRepresentable {
    @Binding var texte: String

    func makeCoordinator() -> Coordinateur { Coordinateur() }

    func makeUIView(context: Context) -> ChampAvecClavier {
        let champ = ChampAvecClavier(frame: .zero)
        champ.placeholder = "Prénom"
        champ.font = UIFont.preferredFont(forTextStyle: .title1)
        champ.textColor = UIColor(hex: 0x33302E)
        champ.autocapitalizationType = .words
        champ.autocorrectionType = .no
        champ.returnKeyType = .done
        champ.clearButtonMode = .whileEditing
        champ.accessibilityLabel = "Prénom"
        champ.delegate = context.coordinator
        champ.addInteraction(UIScribbleInteraction(delegate: context.coordinator))
        let liaison = $texte
        champ.addAction(UIAction { [weak champ] _ in
            liaison.wrappedValue = champ?.text ?? ""
        }, for: .editingChanged)
        return champ
    }

    func updateUIView(_ champ: ChampAvecClavier, context: Context) {
        if champ.text != texte { champ.text = texte }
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

/// Ouvre le clavier dès que le champ est affiché.
final class ChampAvecClavier: UITextField {
    override func didMoveToWindow() {
        super.didMoveToWindow()
        guard window != nil else { return }
        Task { [weak self] in
            // Laisse l'écran finir de s'ouvrir, sinon le clavier peut être refusé.
            try? await Task.sleep(for: .milliseconds(600))
            guard let self, self.window != nil else { return }
            self.becomeFirstResponder()
        }
    }
}
