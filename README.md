# Carnet

Application iPad pour apprendre à dessiner en famille avec l'Apple Pencil.
Version 1.4 : un profil et un carnet par personne, 25 cours de dessin (4 à 8 par niveau),
8 dessins guidés (2 par niveau), une bibliothèque de 110 modèles, des feuilles libres et des outils adaptés à l'âge.

Un cours enchaîne une ou plusieurs notions animées, une question pour l'œil, un dessin d'après
un modèle placé à côté de la feuille, avec comparaison à la demande, puis une création libre.

## Installer sur l'iPad

Il faut iPadOS 17.5 ou plus récent et l'app gratuite Swift Playgrounds (Apple).

1. Télécharger le projet : sur GitHub, choisir la branche, puis **Code > Download ZIP**.
2. Dans l'app Fichiers, toucher le fichier ZIP pour le décompresser.
3. Toucher `Carnet.swiftpm` : il s'ouvre dans Swift Playgrounds.
4. Toucher le bouton de lecture, puis passer en plein écran.

Avant d'importer une nouvelle version, copier les dessins importants avec
**Copier dans Fichiers** : leur conservation d'une version à l'autre n'est pas encore vérifiée.

## Organisation

- `Carnet.swiftpm/Modele` : cours, leçons, rangement des dessins et évaluation des tracés, sans dépendance à l'interface
- `Carnet.swiftpm/Dessin` : feuille PencilKit, outils, enregistrement, voix
- `Carnet.swiftpm/Vues` : écrans SwiftUI
- `Verification` : contrôle de la logique, sans iPad

## Vérifier la logique

Avec Swift installé :

```
swiftc -swift-version 5 Carnet.swiftpm/Modele/*.swift Verification/main.swift -o /tmp/verif && /tmp/verif
```

Avec l'argument `svg`, le programme affiche la planche de toutes les illustrations :
`/tmp/verif svg > /tmp/planche.svg`. Ajouter `modeles` pour la bibliothèque de modèles.

## Ajouter un cours ou un dessin guidé

Ajouter un `Cours` dans `Modele/Cours.swift`, avec ses dessins dans `Modele/Dessins.swift`,
puis lancer la vérification ci-dessus.

Un dessin guidé est une `Lecon` dans `Modele/LeconsGuidees.swift`, à ajouter à `Lecon.toutes`.

Un modèle s'ajoute dans `Modele/Modeles.swift`, avec son dessin dans `Modele/Galerie.swift`.
Les modèles détaillés sont dans `Modele/GalerieAvancee.swift`, leurs conseils et tracés de construction dans `Modele/Conseils.swift`.
Garder des expressions courtes : Swift abandonne la compilation si une expression est trop longue à analyser.

## Calques

À partir de 9 ans, une feuille a trois calques fixes : construction, couleur, dessin. Un dessin fait sur le seul calque « Dessin » garde le format des versions précédentes ; sinon le fichier commence par `CARNET-CALQUES-1` (voir `Modele/Calque.swift`), que les versions antérieures à la 0.9 ne savent pas lire.

## Modèles à la demande

On dessine le modèle dans `Atelier/Paquets.swift`, puis on lance le générateur avec un second argument, `Paquets`. Le fichier `Paquets/Modeles-….json` s'ouvre dans l'application avec « Ajouter des modèles », sur l'écran des profils, sans réinstaller.

Les envies de la famille se notent dans l'application (Modèles, « Demander un modèle »), puis se copient depuis l'écran des profils. Chaque ligne de la demande finit par une référence entre crochets, par exemple `[K7P2M]` : la reporter dans le champ `envie` des modèles qui y répondent, pour que la personne voie « Ton modèle est arrivé ! ». Un modèle par envie, ou plusieurs avec la même référence.

## Sauvegarde

Sur l'écran des profils, choisir un dossier dans Fichiers. Une copie par jour y est écrite (dix jours conservés).
Après l'installation d'une nouvelle version, choisir le même dossier : profils et dessins reviennent, sans écraser ceux déjà présents.

## Modèles techniques

Les modèles les plus complexes sont calculés dans `Atelier/`, hors de l'application, puis enregistrés comme listes de points (`Modele/Points-….swift` pour les modèles, `Modele/PointsCours-….swift` pour les cours).
Après une modification dans `Atelier/` :

    swiftc -swift-version 5 Carnet.swiftpm/Modele/*.swift Atelier/*.swift -o /tmp/generer && /tmp/generer Carnet.swiftpm/Modele
