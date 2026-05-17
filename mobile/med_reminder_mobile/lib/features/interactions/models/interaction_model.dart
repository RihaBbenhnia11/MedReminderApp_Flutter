class InteractionModel {
  final String medicament1;
  final String medicament2;
  final String resultat;
  final double? confiance;
  final String modele;

  InteractionModel({
    required this.medicament1,
    required this.medicament2,
    required this.resultat,
    this.confiance,
    required this.modele,
  });

  factory InteractionModel.fromJson(Map<String, dynamic> json) {
    return InteractionModel(
      medicament1: json['medicament_1'],
      medicament2: json['medicament_2'],
      resultat: json['resultat'],
      confiance: (json['confiance'] as num?)?.toDouble(),
      modele: json['modele'],
    );
  }
}