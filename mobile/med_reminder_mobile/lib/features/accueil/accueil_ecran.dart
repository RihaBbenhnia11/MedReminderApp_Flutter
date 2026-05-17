import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/services/service_stockage_local.dart';
import '../authentification/ecrans/connexion_ecran.dart';
import '../authentification/providers/authentification_provider.dart';
import '../interactions/ecrans/verification_interaction_ecran.dart';
import '../medicaments/ecrans/liste_medicaments_ecran.dart';
import '../rappels/ecrans/rappels_du_jour_ecran.dart';
import '../tableau_bord/ecrans/tableau_bord_ecran.dart';

class AccueilEcran extends ConsumerStatefulWidget {
  const AccueilEcran({super.key});

  @override
  ConsumerState<AccueilEcran> createState() => _AccueilEcranState();
}

class _AccueilEcranState extends ConsumerState<AccueilEcran> {
  int index = 0;

  final pages = const [
    TableauBordEcran(),
    ListeMedicamentsEcran(),
    RappelsDuJourEcran(),
    VerificationInteractionEcran(),
  ];

  Future<void> deconnecter() async {
    await ref.read(authentificationProvider.notifier).deconnexion();

    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const ConnexionEcran()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String>(
      future: ref.read(serviceStockageLocalProvider).getNom(),
      builder: (context, snapshot) {
        final nom = snapshot.data ?? 'Utilisateur';

        return Scaffold(
          appBar: AppBar(
            title: Text('Bonjour $nom'),
            actions: [
              IconButton(
                onPressed: deconnecter,
                icon: const Icon(Icons.logout),
              )
            ],
          ),
          body: pages[index],
          bottomNavigationBar: NavigationBar(
            selectedIndex: index,
            onDestinationSelected: (value) {
              setState(() => index = value);
            },
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.dashboard),
                label: 'Tableau',
              ),
              NavigationDestination(
                icon: Icon(Icons.medication),
                label: 'Médicaments',
              ),
              NavigationDestination(
                icon: Icon(Icons.alarm),
                label: 'Rappels',
              ),
              NavigationDestination(
                icon: Icon(Icons.psychology),
                label: 'IA',
              ),
            ],
          ),
        );
      },
    );
  }
}