class StatistiqueModel {
  final int totalMedicaments;
  final int totalInteractions;
  final int pris;
  final int oublie;
  final int reporte;
  final int enAttente;

  StatistiqueModel({
    required this.totalMedicaments,
    required this.totalInteractions,
    required this.pris,
    required this.oublie,
    required this.reporte,
    required this.enAttente,
  });

  factory StatistiqueModel.fromJson(Map<String, dynamic> json) {
    return StatistiqueModel(
      totalMedicaments: json['total_medicaments'] ?? 0,
      totalInteractions: json['total_interactions'] ?? 0,
      pris: json['pris'] ?? 0,
      oublie: json['oublie'] ?? 0,
      reporte: json['reporte'] ?? 0,
      enAttente: json['en_attente'] ?? 0,
    );
  }
}