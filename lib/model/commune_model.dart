class CommuneModel {
  final int id;
  final int provinceId;
  final String name;

  CommuneModel({
    required this.id,
    required this.provinceId,
    required this.name,
  });

  factory CommuneModel.fromMap(Map<String, dynamic> map) {
    return CommuneModel(
      id: map['id'] as int,
      provinceId: map['province_id'] as int,
      name: map['name'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'province_id': provinceId,
      'name': name,
    };
  }

  factory CommuneModel.fromJson(Map<String, dynamic> json) {
    return CommuneModel(
      id: json['id'] as int,
      provinceId: json['province_id'] as int,
      name: json['name'] as String,
    );
  }

  Map<String, dynamic> toJson() => toMap();
}
