import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/service_stockage_local.dart';
import '../../conseils/providers/conseil_provider.dart';
import '../providers/interaction_provider.dart';

class VerificationInteractionEcran extends ConsumerStatefulWidget {
  const VerificationInteractionEcran({super.key});

  @override
  ConsumerState<VerificationInteractionEcran> createState() =>
      _VerificationInteractionEcranState();
}

class _VerificationInteractionEcranState
    extends ConsumerState<VerificationInteractionEcran> {
  final medicament1Controller = TextEditingController();
  final medicament2Controller = TextEditingController();

  Future<void> verifierInteraction() async {
    final utilisateurId =
        await ref.read(serviceStockageLocalProvider).getUtilisateurId();

    if (utilisateurId == null) return;

    await ref.read(interactionProvider.notifier).verifier(
          utilisateurId: utilisateurId,
          medicament1: medicament1Controller.text.trim(),
          medicament2: medicament2Controller.text.trim(),
        );
  }

  Future<void> genererConseil() async {
    final utilisateurId =
        await ref.read(serviceStockageLocalProvider).getUtilisateurId();
    final nom = await ref.read(serviceStockageLocalProvider).getNom();

    final interaction = ref.read(interactionProvider).interaction;

    if (utilisateurId == null || interaction == null) return;

    final contexte =
        'Interaction entre ${interaction.medicament1} et ${interaction.medicament2}. '
        'Résultat LightGBM : ${interaction.resultat}. '
        'Confiance : ${interaction.confiance}.';

    await ref.read(conseilProvider.notifier).genererConseil(
          utilisateurId: utilisateurId,
          nomUtilisateur: nom,
          typeConseil: 'interaction_medicaments',
          contexte: contexte,
        );
  }

  @override
  Widget build(BuildContext context) {
    final etatInteraction = ref.watch(interactionProvider);
    final etatConseil = ref.watch(conseilProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          TextField(
            controller: medicament1Controller,
            decoration: const InputDecoration(
              labelText: 'Médicament 1',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: medicament2Controller,
            decoration: const InputDecoration(
              labelText: 'Médicament 2',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed:
                  etatInteraction.chargement ? null : verifierInteraction,
              icon: const Icon(Icons.psychology),
              label: etatInteraction.chargement
                  ? const CircularProgressIndicator()
                  : const Text('Vérifier interaction'),
            ),
          ),
          const SizedBox(height: 20),
          if (etatInteraction.erreur != null)
            Text(etatInteraction.erreur!,
                style: const TextStyle(color: Colors.red)),
          if (etatInteraction.interaction != null)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    const Text(
                      'Résultat LightGBM',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    Text('Niveau : ${etatInteraction.interaction!.resultat}'),
                    Text(
                      'Confiance : ${((etatInteraction.interaction!.confiance ?? 0) * 100).toStringAsFixed(2)} %',
                    ),
                    Text('Modèle : ${etatInteraction.interaction!.modele}'),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed:
                          etatConseil.chargement ? null : genererConseil,
                      child: etatConseil.chargement
                          ? const CircularProgressIndicator()
                          : const Text('Générer conseil LLM'),
                    )
                  ],
                ),
              ),
            ),
          if (etatConseil.conseil != null)
            Card(
              color: Colors.teal.shade50,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(etatConseil.conseil!.conseil),
              ),
            ),
          const SizedBox(height: 20),
          const Text(
            'Ces conseils sont indicatifs et ne remplacent pas l’avis d’un médecin ou pharmacien.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.red),
          ),
        ],
      ),
    );
  }
}