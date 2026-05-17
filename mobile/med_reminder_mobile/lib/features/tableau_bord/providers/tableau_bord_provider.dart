import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/service_api.dart';
import '../models/statistique_model.dart';

class EtatTableauBord {
  final bool chargement;
  final String? erreur;
  final StatistiqueModel? statistique;

  EtatTableauBord({
    this.chargement = false,
    this.erreur,
    this.statistique,
  });
}

final tableauBordProvider =
    StateNotifierProvider<TableauBordNotifier, EtatTableauBord>((ref) {
  return TableauBordNotifier(ref);
});

class TableauBordNotifier extends StateNotifier<EtatTableauBord> {
  final Ref ref;

  TableauBordNotifier(this.ref) : super(EtatTableauBord());

  Future<void> chargerStatistiques(int utilisateurId) async {
    state = EtatTableauBord(chargement: true);

    try {
      final api = ref.read(serviceApiProvider);
      final response = await api.get('/rappels/statistiques/$utilisateurId');

      state = EtatTableauBord(
        statistique: StatistiqueModel.fromJson(response),
      );
    } catch (e) {
      state = EtatTableauBord(erreur: e.toString());
    }
  }
}