import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/service_stockage_local.dart';
import '../../accueil/accueil_ecran.dart';
import 'connexion_ecran.dart';

class SplashEcran extends ConsumerStatefulWidget {
  const SplashEcran({super.key});

  @override
  ConsumerState<SplashEcran> createState() => _SplashEcranState();
}

class _SplashEcranState extends ConsumerState<SplashEcran> {
  @override
  void initState() {
    super.initState();
    verifierSession();
  }

  Future<void> verifierSession() async {
    await Future.delayed(const Duration(seconds: 1));

    final connecte =
        await ref.read(serviceStockageLocalProvider).estConnecte();

    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => connecte ? const AccueilEcran() : const ConnexionEcran(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.medication, size: 80, color: Colors.teal),
            SizedBox(height: 16),
            Text(
              'MedReminder Intelligent',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 16),
            CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }
}