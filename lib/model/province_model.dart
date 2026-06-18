class ProvinceModel {
  final int id;
  final int regionId;
  final String name;

  ProvinceModel({
    required this.id,
    required this.regionId,
    required this.name,
  });

  factory ProvinceModel.fromMap(Map<String, dynamic> map) {
    return ProvinceModel(
      id: map['id'] as int,
      regionId: map['region_id'] as int,
      name: map['name'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'region_id': regionId,
      'name': name,
    };
  }

  factory ProvinceModel.fromJson(Map<String, dynamic> json) {
    return ProvinceModel(
      id: json['id'] as int,
      regionId: json['region_id'] as int,
      name: json['name'] as String,
    );
  }

  Map<String, dynamic> toJson() => toMap();
}
