import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../accueil/accueil_ecran.dart';
import '../providers/authentification_provider.dart';
import 'inscription_ecran.dart';

class ConnexionEcran extends ConsumerStatefulWidget {
  const ConnexionEcran({super.key});

  @override
  ConsumerState<ConnexionEcran> createState() => _ConnexionEcranState();
}

class _ConnexionEcranState extends ConsumerState<ConnexionEcran> {
  final formKey = GlobalKey<FormState>();
  final emailController = TextEditingController();
  final motDePasseController = TextEditingController();

  @override
  void dispose() {
    emailController.dispose();
    motDePasseController.dispose();
    super.dispose();
  }

  Future<void> connecter() async {
    if (!formKey.currentState!.validate()) return;

    final succes = await ref.read(authentificationProvider.notifier).connexion(
          email: emailController.text.trim(),
          motDePasse: motDePasseController.text.trim(),
        );

    if (!mounted) return;

    if (succes) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Connexion réussie')),
      );

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const AccueilEcran()),
      );
    } else {
      final erreur = ref.read(authentificationProvider).erreur;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(erreur ?? 'Erreur de connexion')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final etat = ref.watch(authentificationProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Connexion')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 450),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Form(
                  key: formKey,
                  child: Column(
                    children: [
                      const Icon(Icons.medication,
                          size: 70, color: Colors.teal),
                      const SizedBox(height: 12),
                      const Text(
                        'MedReminder Intelligent',
                        style: TextStyle(
                            fontSize: 22, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 25),
                      TextFormField(
                        controller: emailController,
                        decoration: const InputDecoration(
                          labelText: 'Email',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.email),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Email obligatoire';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: motDePasseController,
                        obscureText: true,
                        decoration: const InputDecoration(
                          labelText: 'Mot de passe',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.lock),
                        ),
                        validator: (value) {
                          if (value == null || value.length < 4) {
                            return 'Mot de passe invalide';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: etat.chargement ? null : connecter,
                          child: etat.chargement
                              ? const CircularProgressIndicator()
                              : const Text('Se connecter'),
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const InscriptionEcran(),
                            ),
                          );
                        },
                        child: const Text('Créer un compte'),
                      )
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}