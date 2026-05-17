class RappelModel {
  final int id;
  final int utilisateurId;
  final int medicamentId;
  final String? nomMedicament;
  final String? dosage;
  final String? datePrevue;
  final String? heurePrevue;
  final String? heureReelle;
  final String statut;
  final int minutesReport;

  RappelModel({
    required this.id,
    required this.utilisateurId,
    required this.medicamentId,
    this.nomMedicament,
    this.dosage,
    this.datePrevue,
    this.heurePrevue,
    this.heureReelle,
    required this.statut,
    required this.minutesReport,
  });

  factory RappelModel.fromJson(Map<String, dynamic> json) {
    return RappelModel(
      id: json['id'],
      utilisateurId: json['utilisateur_id'],
      medicamentId: json['medicament_id'],
      nomMedicament: json['nom_medicament'],
      dosage: json['dosage'],
      datePrevue: json['date_prevue'],
      heurePrevue: json['heure_prevue'],
      heureReelle: json['heure_reelle'],
      statut: json['statut'] ?? 'en_attente',
      minutesReport: json['minutes_report'] ?? 0,
    );
  }
}