class UtilisateurModel {
  final int id;
  final String nom;
  final String email;
  final int? age;

  UtilisateurModel({
    required this.id,
    required this.nom,
    required this.email,
    this.age,
  });

  factory UtilisateurModel.fromJson(Map<String, dynamic> json) {
    return UtilisateurModel(
      id: json['id'],
      nom: json['nom'],
      email: json['email'],
      age: json['age'],
    );
  }
}