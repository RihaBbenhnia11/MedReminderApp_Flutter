import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/service_api.dart';
import '../models/conseil_model.dart';

class EtatConseil {
  final bool chargement;
  final String? erreur;
  final ConseilModel? conseil;

  EtatConseil({
    this.chargement = false,
    this.erreur,
    this.conseil,
  });
}

final conseilProvider =
    StateNotifierProvider<ConseilNotifier, EtatConseil>((ref) {
  return ConseilNotifier(ref);
});

class ConseilNotifier extends StateNotifier<EtatConseil> {
  final Ref ref;

  ConseilNotifier(this.ref) : super(EtatConseil());

  Future<void> genererConseil({
    required int utilisateurId,
    required String nomUtilisateur,
    required String typeConseil,
    required String contexte,
  }) async {
    state = EtatConseil(chargement: true);

    try {
      final api = ref.read(serviceApiProvider);

      final response = await api.post('/generer-conseil', {
        'utilisateur_id': utilisateurId,
        'nom_utilisateur': nomUtilisateur,
        'type_conseil': typeConseil,
        'contexte': contexte,
      });

      state = EtatConseil(
        conseil: ConseilModel.fromJson(response),
      );
    } catch (e) {
      state = EtatConseil(erreur: e.toString());
    }
  }
}