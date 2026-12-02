import 'package:flutter/material.dart';

class RulesScreen extends StatelessWidget {
  const RulesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Règles du jeu')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          _Section('But du jeu',
              'Capturer plus de 24 graines (au moins 25) pour gagner la partie.'),
          _Section('Plateau',
              '12 trous répartis en 2 rangées de 6. Chaque joueur possède la rangée '
              'de son côté. Au départ, chaque trou contient 4 graines.'),
          _Section('Jouer un coup',
              'Choisissez un trou non vide de votre côté, prenez toutes ses graines '
              'et semez-les une par une dans les trous suivants, dans le sens '
              'inverse des aiguilles d\'une montre. Si le trou de départ contient '
              '12 graines ou plus, il est sauté pendant le semis.'),
          _Section('Capturer',
              'Si votre dernière graine tombe chez l\'adversaire dans un trou qui '
              'contient alors 2 ou 3 graines, vous les capturez. Vous remontez '
              'ensuite les trous précédents (côté adversaire) et capturez tant '
              'qu\'ils contiennent 2 ou 3 graines.'),
          _Section('Nourrir l\'adversaire',
              'Si l\'adversaire n\'a plus de graines, vous devez jouer un coup qui '
              'lui en donne. Un coup qui capturerait toutes ses graines d\'un seul '
              'coup est joué sans capture.'),
          _Section('Fin de partie',
              'La partie s\'arrête quand un joueur a capturé 25 graines ou plus, '
              'ou quand plus aucun coup n\'est possible. Le joueur qui a le plus '
              'de graines capturées gagne.'),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section(this.title, this.body);

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(body),
          ],
        ),
      ),
    );
  }
}