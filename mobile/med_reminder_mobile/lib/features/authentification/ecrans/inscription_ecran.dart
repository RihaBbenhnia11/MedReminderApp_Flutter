import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../accueil/accueil_ecran.dart';
import '../providers/authentification_provider.dart';

class InscriptionEcran extends ConsumerStatefulWidget {
  const InscriptionEcran({super.key});

  @override
  ConsumerState<InscriptionEcran> createState() => _InscriptionEcranState();
}

class _InscriptionEcranState extends ConsumerState<InscriptionEcran> {
  final formKey = GlobalKey<FormState>();
  final nomController = TextEditingController();
  final emailController = TextEditingController();
  final ageController = TextEditingController();
  final motDePasseController = TextEditingController();

  @override
  void dispose() {
    nomController.dispose();
    emailController.dispose();
    ageController.dispose();
    motDePasseController.dispose();
    super.dispose();
  }

  Future<void> inscrire() async {
    if (!formKey.currentState!.validate()) return;

    final succes =
        await ref.read(authentificationProvider.notifier).inscription(
              nom: nomController.text.trim(),
              email: emailController.text.trim(),
              motDePasse: motDePasseController.text.trim(),
              age: int.parse(ageController.text.trim()),
            );

    if (!mounted) return;

    if (succes) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Inscription réussie')),
      );

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const AccueilEcran()),
      );
    } else {
      final erreur = ref.read(authentificationProvider).erreur;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(erreur ?? 'Erreur inscription')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final etat = ref.watch(authentificationProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Inscription')),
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
                      const Icon(Icons.person_add,
                          size: 70, color: Colors.teal),
                      const SizedBox(height: 20),
                      TextFormField(
                        controller: nomController,
                        decoration: const InputDecoration(
                          labelText: 'Nom',
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) =>
                            value == null || value.isEmpty ? 'Nom obligatoire' : null,
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: emailController,
                        decoration: const InputDecoration(
                          labelText: 'Email',
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) =>
                            value == null || value.isEmpty ? 'Email obligatoire' : null,
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: ageController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Âge',
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) =>
                            int.tryParse(value ?? '') == null ? 'Âge invalide' : null,
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: motDePasseController,
                        obscureText: true,
                        decoration: const InputDecoration(
                          labelText: 'Mot de passe',
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) =>
                            value == null || value.length < 4 ? 'Mot de passe invalide' : null,
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: etat.chargement ? null : inscrire,
                          child: etat.chargement
                              ? const CircularProgressIndicator()
                              : const Text('Créer le compte'),
                        ),
                      ),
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