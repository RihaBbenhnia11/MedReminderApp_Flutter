import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/service_stockage_local.dart';
import '../../../core/widgets/chargement_widget.dart';
import '../providers/medicament_provider.dart';
import '../widgets/carte_medicament.dart';
import 'ajout_medicament_ecran.dart';

class ListeMedicamentsEcran extends ConsumerStatefulWidget {
  const ListeMedicamentsEcran({super.key});

  @override
  ConsumerState<ListeMedicamentsEcran> createState() =>
      _ListeMedicamentsEcranState();
}

class _ListeMedicamentsEcranState extends ConsumerState<ListeMedicamentsEcran> {
  int? utilisateurId;

  @override
  void initState() {
    super.initState();
    charger();
  }

  Future<void> charger() async {
    utilisateurId =
        await ref.read(serviceStockageLocalProvider).getUtilisateurId();

    if (utilisateurId != null) {
      await ref
          .read(medicamentProvider.notifier)
          .chargerMedicaments(utilisateurId!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final etat = ref.watch(medicamentProvider);

    return Scaffold(
      body: etat.chargement
          ? const ChargementWidget()
          : etat.erreur != null
              ? Center(child: Text(etat.erreur!))
              : etat.medicaments.isEmpty
                  ? const Center(child: Text('Aucun médicament ajouté'))
                  : RefreshIndicator(
                      onRefresh: charger,
                      child: ListView.builder(
                        padding: const EdgeInsets.all(12),
                        itemCount: etat.medicaments.length,
                        itemBuilder: (context, index) {
                          final medicament = etat.medicaments[index];

                          return CarteMedicament(
                            medicament: medicament,
                            onSupprimer: () async {
                              if (medicament.id == null ||
                                  utilisateurId == null) {
                                return;
                              }

                              final succes = await ref
                                  .read(medicamentProvider.notifier)
                                  .supprimerMedicament(
                                    medicament.id!,
                                    utilisateurId!,
                                  );

                              if (!mounted) return;

                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    succes
                                        ? 'Médicament supprimé'
                                        : 'Erreur suppression',
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ),
      floatingActionButton: FloatingActionButton(
        onPressed: utilisateurId == null
            ? null
            : () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AjoutMedicamentEcran(
                      utilisateurId: utilisateurId!,
                    ),
                  ),
                ).then((_) => charger());
              },
        child: const Icon(Icons.add),
      ),
    );
  }
}