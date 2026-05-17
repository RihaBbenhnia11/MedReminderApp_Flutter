class MedicamentModel {
  final int? id;
  final int utilisateurId;
  final String nom;
  final String? dosage;
  final String? forme;
  final String? frequence;
  final String? heures;
  final String? dateDebut;
  final String? dateFin;
  final String? notes;

  MedicamentModel({
    this.id,
    required this.utilisateurId,
    required this.nom,
    this.dosage,
    this.forme,
    this.frequence,
    this.heures,
    this.dateDebut,
    this.dateFin,
    this.notes,
  });

  factory MedicamentModel.fromJson(Map<String, dynamic> json) {
    return MedicamentModel(
      id: json['id'],
      utilisateurId: json['utilisateur_id'],
      nom: json['nom'],
      dosage: json['dosage'],
      forme: json['forme'],
      frequence: json['frequence'],
      heures: json['heures'],
      dateDebut: json['date_debut'],
      dateFin: json['date_fin'],
      notes: json['notes'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'utilisateur_id': utilisateurId,
      'nom': nom,
      'dosage': dosage,
      'forme': forme,
      'frequence': frequence,
      'heures': heures,
      'date_debut': dateDebut,
      'date_fin': dateFin,
      'notes': notes,
    };
  }
}