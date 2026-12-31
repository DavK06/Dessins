import SwiftUI
import UniformTypeIdentifiers

struct ImagePNG: FileDocument {
    static var readableContentTypes: [UTType] { [.png] }
    let donnees: Data

    init(donnees: Data) { self.donnees = donnees }

    init(configuration: ReadConfiguration) throws {
        donnees = configuration.file.regularFileContents ?? Data()
    }

    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        FileWrapper(regularFileWithContents: donnees)
    }
}

/// Copie le dessin dans l'app Fichiers, hors de l'application.
struct BoutonExport: View {
    let nom: String
    @ObservedObject var controleur: ControleurFeuille

    @State private var document: ImagePNG?
    @State private var ouvert = false
    @State private var echec = false

    var body: some View {
        Button("Copier dans Fichiers") {
            guard let donnees = controleur.image().pngData() else {
                echec = true
                return
            }
            document = ImagePNG(donnees: donnees)
            ouvert = true
        }
        .buttonStyle(BoutonSecondaire())
        .disabled(controleur.estVide)
        .fileExporter(isPresented: $ouvert, document: document, contentType: .png, defaultFilename: nom) { resultat in
            if case .failure = resultat { echec = true }
        }
        .alert("La copie n'a pas fonctionné", isPresented: $echec) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Le dessin est toujours dans l'application. Réessayez en choisissant un autre dossier.")
        }
    }
}
