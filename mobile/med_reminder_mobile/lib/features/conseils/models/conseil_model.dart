class ConseilModel {
  final int conseilId;
  final String conseil;

  ConseilModel({
    required this.conseilId,
    required this.conseil,
  });

  factory ConseilModel.fromJson(Map<String, dynamic> json) {
    return ConseilModel(
      conseilId: json['conseil_id'],
      conseil: json['conseil'],
    );
  }
}