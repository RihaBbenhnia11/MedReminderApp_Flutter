import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/service_api.dart';
import '../models/interaction_model.dart';

class EtatInteraction {
  final bool chargement;
  final String? erreur;
  final InteractionModel? interaction;

  EtatInteraction({
    this.chargement = false,
    this.erreur,
    this.interaction,
  });
}

final interactionProvider =
    StateNotifierProvider<InteractionNotifier, EtatInteraction>((ref) {
  return InteractionNotifier(ref);
});

class InteractionNotifier extends StateNotifier<EtatInteraction> {
  final Ref ref;

  InteractionNotifier(this.ref) : super(EtatInteraction());

  Future<void> verifier({
    required int utilisateurId,
    required String medicament1,
    required String medicament2,
  }) async {
    state = EtatInteraction(chargement: true);

    try {
      final api = ref.read(serviceApiProvider);

      final response = await api.post('/verifier-interaction', {
        'utilisateur_id': utilisateurId,
        'medicament_1': medicament1,
        'medicament_2': medicament2,
      });

      final interaction =
          InteractionModel.fromJson(response['interaction']);

      state = EtatInteraction(interaction: interaction);
    } catch (e) {
      state = EtatInteraction(erreur: e.toString());
    }
  }
}