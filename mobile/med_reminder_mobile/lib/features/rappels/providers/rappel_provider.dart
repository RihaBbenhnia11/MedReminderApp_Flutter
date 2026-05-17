import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/service_api.dart';
import '../models/rappel_model.dart';

class EtatRappel {
  final bool chargement;
  final String? erreur;
  final List<RappelModel> rappels;

  EtatRappel({
    this.chargement = false,
    this.erreur,
    this.rappels = const [],
  });
}

final rappelProvider = StateNotifierProvider<RappelNotifier, EtatRappel>((ref) {
  return RappelNotifier(ref);
});

class RappelNotifier extends StateNotifier<EtatRappel> {
  final Ref ref;

  RappelNotifier(this.ref) : super(EtatRappel());

  Future<void> chargerRappelsDuJour(int utilisateurId) async {
    state = EtatRappel(chargement: true);

    try {
      final api = ref.read(serviceApiProvider);
      final response = await api.get('/rappels/aujourdhui/$utilisateurId');

      final liste = (response['rappels'] as List)
          .map((e) => RappelModel.fromJson(e))
          .toList();

      state = EtatRappel(rappels: liste);
    } catch (e) {
      state = EtatRappel(erreur: e.toString());
    }
  }

  Future<void> marquerPris(int rappelId, int utilisateurId) async {
    final api = ref.read(serviceApiProvider);
    await api.put('/rappels/$rappelId/pris');
    await chargerRappelsDuJour(utilisateurId);
  }

  Future<void> marquerOublie(int rappelId, int utilisateurId) async {
    final api = ref.read(serviceApiProvider);
    await api.put('/rappels/$rappelId/oublie');
    await chargerRappelsDuJour(utilisateurId);
  }

  Future<void> reporter(int rappelId, int utilisateurId, int minutes) async {
    final api = ref.read(serviceApiProvider);
    await api.put('/rappels/$rappelId/reporter', {
      'minutes_report': minutes,
    });
    await chargerRappelsDuJour(utilisateurId);
  }
}