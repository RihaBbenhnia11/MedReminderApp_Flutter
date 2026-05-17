import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/service_api.dart';
import '../models/medicament_model.dart';

class EtatMedicament {
  final bool chargement;
  final String? erreur;
  final List<MedicamentModel> medicaments;

  EtatMedicament({
    this.chargement = false,
    this.erreur,
    this.medicaments = const [],
  });
}

final medicamentProvider =
    StateNotifierProvider<MedicamentNotifier, EtatMedicament>((ref) {
  return MedicamentNotifier(ref);
});

class MedicamentNotifier extends StateNotifier<EtatMedicament> {
  final Ref ref;

  MedicamentNotifier(this.ref) : super(EtatMedicament());

  Future<void> chargerMedicaments(int utilisateurId) async {
    state = EtatMedicament(chargement: true);

    try {
      final api = ref.read(serviceApiProvider);
      final response = await api.get('/medicaments/$utilisateurId');

      final liste = (response['medicaments'] as List)
          .map((e) => MedicamentModel.fromJson(e))
          .toList();

      state = EtatMedicament(medicaments: liste);
    } catch (e) {
      state = EtatMedicament(erreur: e.toString());
    }
  }

  Future<bool> ajouterMedicament(MedicamentModel medicament) async {
    state = EtatMedicament(
      chargement: true,
      medicaments: state.medicaments,
    );

    try {
      final api = ref.read(serviceApiProvider);
      await api.post('/medicaments', medicament.toJson());

      await chargerMedicaments(medicament.utilisateurId);
      return true;
    } catch (e) {
      state = EtatMedicament(
        erreur: e.toString(),
        medicaments: state.medicaments,
      );
      return false;
    }
  }

  Future<bool> supprimerMedicament(int medicamentId, int utilisateurId) async {
    try {
      final api = ref.read(serviceApiProvider);
      await api.delete('/medicaments/$medicamentId');

      await chargerMedicaments(utilisateurId);
      return true;
    } catch (e) {
      state = EtatMedicament(
        erreur: e.toString(),
        medicaments: state.medicaments,
      );
      return false;
    }
  }
}