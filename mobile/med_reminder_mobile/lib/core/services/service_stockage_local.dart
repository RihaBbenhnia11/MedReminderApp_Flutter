import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

final serviceStockageLocalProvider = Provider<ServiceStockageLocal>((ref) {
  return ServiceStockageLocal();
});

class ServiceStockageLocal {
  Future<void> sauvegarderSession({
    required int utilisateurId,
    required String nom,
    required String email,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setBool('est_connecte', true);
    await prefs.setInt('utilisateur_id', utilisateurId);
    await prefs.setString('nom', nom);
    await prefs.setString('email', email);
  }

  Future<bool> estConnecte() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('est_connecte') ?? false;
  }

  Future<int?> getUtilisateurId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt('utilisateur_id');
  }

  Future<String> getNom() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('nom') ?? 'Utilisateur';
  }

  Future<String> getEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('email') ?? '';
  }

  Future<void> deconnecter() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}