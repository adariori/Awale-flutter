# Awalé (Flutter)

Jeu d'Awalé : 2 joueurs ou contre l'IA (facile / moyen / difficile).

## Lancer
    flutter pub get
    flutter run -d chrome

## Structure
- `lib/models`, `lib/logic` : logique pure du jeu (testable)
- `lib/providers` : état de l'application (Provider)
- `lib/screens`, `lib/widgets` : interface
- `lib/services` : sons

## Équipe
- Membre 1 : logique du jeu et tests
- Membre 2 : interface et animations
- Membre 3 : intégration, IA, paramètres, sons

## Git
Une branche par fonctionnalité (`feature/logic`, `feature/ui`, `feature/ai`), fusion par pull request.