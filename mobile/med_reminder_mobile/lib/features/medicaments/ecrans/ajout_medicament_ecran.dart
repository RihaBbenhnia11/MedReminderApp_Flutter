import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/medicament_model.dart';
import '../providers/medicament_provider.dart';

class AjoutMedicamentEcran extends ConsumerStatefulWidget {
  final int utilisateurId;

  const AjoutMedicamentEcran({
    super.key,
    required this.utilisateurId,
  });

  @override
  ConsumerState<AjoutMedicamentEcran> createState() =>
      _AjoutMedicamentEcranState();
}

class _AjoutMedicamentEcranState extends ConsumerState<AjoutMedicamentEcran> {
  final formKey = GlobalKey<FormState>();

  final nomController = TextEditingController();
  final dosageController = TextEditingController();
  final formeController = TextEditingController();
  final frequenceController = TextEditingController();
  final heuresController = TextEditingController();
  final dateDebutController = TextEditingController();
  final dateFinController = TextEditingController();
  final notesController = TextEditingController();

  @override
  void dispose() {
    nomController.dispose();
    dosageController.dispose();
    formeController.dispose();
    frequenceController.dispose();
    heuresController.dispose();
    dateDebutController.dispose();
    dateFinController.dispose();
    notesController.dispose();
    super.dispose();
  }

  Future<void> enregistrer() async {
    if (!formKey.currentState!.validate()) return;

    final medicament = MedicamentModel(
      utilisateurId: widget.utilisateurId,
      nom: nomController.text.trim(),
      dosage: dosageController.text.trim(),
      forme: formeController.text.trim(),
      frequence: frequenceController.text.trim(),
      heures: heuresController.text.trim(),
      dateDebut: dateDebutController.text.trim(),
      dateFin: dateFinController.text.trim(),
      notes: notesController.text.trim(),
    );

    final succes = await ref
        .read(medicamentProvider.notifier)
        .ajouterMedicament(medicament);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          succes
              ? 'Médicament ajouté et rappels générés'
              : 'Erreur ajout médicament',
        ),
      ),
    );

    if (succes) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final etat = ref.watch(medicamentProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Ajouter médicament')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: formKey,
          child: Column(
            children: [
              champ(nomController, 'Nom médicament', obligatoire: true),
              champ(dosageController, 'Dosage ex: 500mg'),
              champ(formeController, 'Forme ex: comprimé'),
              champ(frequenceController, 'Fréquence ex: 2 fois par jour'),
              champ(heuresController, 'Heures ex: 08:00,20:00',
                  obligatoire: true),
              champ(dateDebutController, 'Date début ex: 2026-05-14',
                  obligatoire: true),
              champ(dateFinController, 'Date fin ex: 2026-05-20',
                  obligatoire: true),
              champ(notesController, 'Notes'),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: etat.chargement ? null : enregistrer,
                  child: etat.chargement
                      ? const CircularProgressIndicator()
                      : const Text('Enregistrer'),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget champ(
    TextEditingController controller,
    String label, {
    bool obligatoire = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        validator: obligatoire
            ? (value) =>
                value == null || value.isEmpty ? 'Champ obligatoire' : null
            : null,
      ),
    );
  }
}