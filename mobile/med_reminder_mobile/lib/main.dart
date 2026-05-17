import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/services/service_notification.dart';
import 'features/authentification/ecrans/splash_ecran.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await ServiceNotification().initialiser();

  runApp(
    const ProviderScope(      //permettre l'utilisation de revirpod dans tous les écrans
      child: MedReminderApp(),
    ),
  );
}

class MedReminderApp extends StatelessWidget {
  const MedReminderApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MedReminder Intelligent',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.teal,
        useMaterial3: true,
      ),
      home: const SplashEcran(),
    );
  }
}