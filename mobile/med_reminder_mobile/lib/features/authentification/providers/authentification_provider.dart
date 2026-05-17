import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/service_api.dart';
import '../../../core/services/service_stockage_local.dart';
import '../models/utilisateur_model.dart';

class EtatAuthentification {
  final bool chargement;
  final String? erreur;
  final UtilisateurModel? utilisateur;

  EtatAuthentification({
    this.chargement = false,
    this.erreur,
    this.utilisateur,
  });
}

final authentificationProvider =
    StateNotifierProvider<AuthentificationNotifier, EtatAuthentification>((ref) {
  return AuthentificationNotifier(ref);
});

class AuthentificationNotifier extends StateNotifier<EtatAuthentification> {
  final Ref ref;

  AuthentificationNotifier(this.ref) : super(EtatAuthentification());

  Future<bool> connexion({
    required String email,
    required String motDePasse,
  }) async {
    state = EtatAuthentification(chargement: true);

    try {
      final api = ref.read(serviceApiProvider);

      final response = await api.post('/connexion', {
        'email': email,
        'mot_de_passe': motDePasse,
      });

      final utilisateur = UtilisateurModel.fromJson(response['utilisateur']);

      await ref.read(serviceStockageLocalProvider).sauvegarderSession(
            utilisateurId: utilisateur.id,
            nom: utilisateur.nom,
            email: utilisateur.email,
          );

      state = EtatAuthentification(utilisateur: utilisateur);
      return true;
    } catch (e) {
      state = EtatAuthentification(erreur: e.toString());
      return false;
    }
  }

  Future<bool> inscription({
    required String nom,
    required String email,
    required String motDePasse,
    required int age,
  }) async {
    state = EtatAuthentification(chargement: true);

    try {
      final api = ref.read(serviceApiProvider);

      final response = await api.post('/inscription', {
        'nom': nom,
        'email': email,
        'mot_de_passe': motDePasse,
        'age': age,
      });

      final utilisateur = UtilisateurModel.fromJson(response['utilisateur']);

      await ref.read(serviceStockageLocalProvider).sauvegarderSession(
            utilisateurId: utilisateur.id,
            nom: utilisateur.nom,
            email: utilisateur.email,
          );

      state = EtatAuthentification(utilisateur: utilisateur);
      return true;
    } catch (e) {
      state = EtatAuthentification(erreur: e.toString());
      return false;
    }
  }

  Future<void> deconnexion() async {
    await ref.read(serviceStockageLocalProvider).deconnecter();
    state = EtatAuthentification();
  }
}