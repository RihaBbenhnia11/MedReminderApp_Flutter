import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/service_stockage_local.dart';
import '../../../core/widgets/chargement_widget.dart';
import '../providers/rappel_provider.dart';
import '../widgets/carte_rappel.dart';

class RappelsDuJourEcran extends ConsumerStatefulWidget {
  const RappelsDuJourEcran({super.key});

  @override
  ConsumerState<RappelsDuJourEcran> createState() => _RappelsDuJourEcranState();
}

class _RappelsDuJourEcranState extends ConsumerState<RappelsDuJourEcran> {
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
      await ref.read(rappelProvider.notifier).chargerRappelsDuJour(utilisateurId!);
    }
  }

  Future<void> afficherChoixReport(int rappelId) async {
    final minutes = await showModalBottomSheet<int>(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: const Text('Reporter de 10 minutes'),
                onTap: () => Navigator.pop(context, 10),
              ),
              ListTile(
                title: const Text('Reporter de 30 minutes'),
                onTap: () => Navigator.pop(context, 30),
              ),
              ListTile(
                title: const Text('Reporter de 1 heure'),
                onTap: () => Navigator.pop(context, 60),
              ),
            ],
          ),
        );
      },
    );

    if (minutes != null && utilisateurId != null) {
      await ref.read(rappelProvider.notifier).reporter(
            rappelId,
            utilisateurId!,
            minutes,
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    final etat = ref.watch(rappelProvider);

    if (etat.chargement) return const ChargementWidget();

    if (etat.erreur != null) {
      return Center(child: Text(etat.erreur!));
    }

    if (etat.rappels.isEmpty) {
      return const Center(child: Text('Aucun rappel aujourd’hui'));
    }

    return RefreshIndicator(
      onRefresh: charger,
      child: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: etat.rappels.length,
        itemBuilder: (context, index) {
          final rappel = etat.rappels[index];

          return CarteRappel(
            rappel: rappel,
            onPris: () async {
              await ref.read(rappelProvider.notifier).marquerPris(
                    rappel.id,
                    utilisateurId!,
                  );

              if (!mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Prise enregistrée')),
              );
            },
            onOublie: () async {
              await ref.read(rappelProvider.notifier).marquerOublie(
                    rappel.id,
                    utilisateurId!,
                  );
            },
            onReporter: () => afficherChoixReport(rappel.id),
          );
        },
      ),
    );
  }
}