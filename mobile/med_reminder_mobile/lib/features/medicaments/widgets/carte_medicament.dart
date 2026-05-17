import 'package:flutter/material.dart';

import '../models/medicament_model.dart';

class CarteMedicament extends StatelessWidget {
  final MedicamentModel medicament;
  final VoidCallback onSupprimer;

  const CarteMedicament({
    super.key,
    required this.medicament,
    required this.onSupprimer,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: const CircleAvatar(
          child: Icon(Icons.medication),
        ),
        title: Text(medicament.nom),
        subtitle: Text(
          '${medicament.dosage ?? ''} - ${medicament.heures ?? ''}',
        ),
        trailing: IconButton(
          onPressed: onSupprimer,
          icon: const Icon(Icons.delete, color: Colors.red),
        ),
      ),
    );
  }
}