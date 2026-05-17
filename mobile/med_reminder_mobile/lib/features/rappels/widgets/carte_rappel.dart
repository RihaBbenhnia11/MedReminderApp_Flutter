import 'package:flutter/material.dart';

import '../models/rappel_model.dart';

class CarteRappel extends StatelessWidget {
  final RappelModel rappel;
  final VoidCallback onPris;
  final VoidCallback onOublie;
  final VoidCallback onReporter;

  const CarteRappel({
    super.key,
    required this.rappel,
    required this.onPris,
    required this.onOublie,
    required this.onReporter,
  });

  Color couleurStatut() {
    switch (rappel.statut) {
      case 'pris':
        return Colors.green;
      case 'oublie':
        return Colors.red;
      case 'reporte':
        return Colors.orange;
      default:
        return Colors.blueGrey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              rappel.nomMedicament ?? 'Médicament',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Text('Dosage : ${rappel.dosage ?? '-'}'),
            Text('Heure : ${rappel.heurePrevue ?? '-'}'),
            const SizedBox(height: 8),
            Chip(
              label: Text(rappel.statut),
              backgroundColor: couleurStatut().withOpacity(0.15),
              labelStyle: TextStyle(color: couleurStatut()),
            ),
            if (rappel.statut == 'en_attente' || rappel.statut == 'reporte')
              Row(
                children: [
                  TextButton.icon(
                    onPressed: onPris,
                    icon: const Icon(Icons.check),
                    label: const Text('Pris'),
                  ),
                  TextButton.icon(
                    onPressed: onReporter,
                    icon: const Icon(Icons.schedule),
                    label: const Text('Reporter'),
                  ),
                  TextButton.icon(
                    onPressed: onOublie,
                    icon: const Icon(Icons.close),
                    label: const Text('Oublié'),
                  ),
                ],
              )
          ],
        ),
      ),
    );
  }
}