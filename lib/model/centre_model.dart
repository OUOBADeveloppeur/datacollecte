import 'dart:convert';

class CentreModel {
  final int? id;
  final String collectorName;
  final String collectionDate;
  final String centerName;
  final int regionId;
  final int provinceId;
  final int communeId;
  final String neighborhood;
  final double gpsLatitude;
  final double gpsLongitude;
  final double gpsAltitude;
  final double gpsPrecision;
  final String accessRoadsPracticable; // "Oui" or "Non"
  final String buildingType;
  final int roomCount;
  final int officeCountPerRoom;
  final double approximateArea;
  final int seatingCapacity;
  final String secureOpenings; // "Oui" or "Non"
  final String guardSecurity; // "Oui" or "Non"
  final String keepEquipmentAtNight; // "Oui" or "Non"
  final String outdoorSpaceAvailable; // "Oui" or "Non"
  final String toiletsAvailable; // "Oui" or "Non"
  final String electricitySonabel; // "Oui" or "Non"
  final String resinaInterconnected; // "Oui" or "Non"
  final double? internetMoovDown;
  final double? internetMoovUp;
  final double? internetOrangeDown;
  final double? internetOrangeUp;
  final double? internetTelecelDown;
  final double? internetTelecelUp;
  final List<String> specificGroups;
  final String dominantLocalLanguages;
  final String specialObservations;
  final String? centerPhotoPath;
  final String? centerPhoto2Path;
  final bool isSynced;

  CentreModel({
    this.id,
    required this.collectorName,
    required this.collectionDate,
    required this.centerName,
    required this.regionId,
    required this.provinceId,
    required this.communeId,
    required this.neighborhood,
    required this.gpsLatitude,
    required this.gpsLongitude,
    required this.gpsAltitude,
    required this.gpsPrecision,
    required this.accessRoadsPracticable,
    required this.buildingType,
    required this.roomCount,
    required this.officeCountPerRoom,
    required this.approximateArea,
    required this.seatingCapacity,
    required this.secureOpenings,
    required this.guardSecurity,
    required this.keepEquipmentAtNight,
    required this.outdoorSpaceAvailable,
    required this.toiletsAvailable,
    required this.electricitySonabel,
    required this.resinaInterconnected,
    this.internetMoovDown,
    this.internetMoovUp,
    this.internetOrangeDown,
    this.internetOrangeUp,
    this.internetTelecelDown,
    this.internetTelecelUp,
    required this.specificGroups,
    required this.dominantLocalLanguages,
    required this.specialObservations,
    this.centerPhotoPath,
    this.centerPhoto2Path,
    this.isSynced = false,
  });

  CentreModel copyWith({
    int? id,
    String? collectorName,
    String? collectionDate,
    String? centerName,
    int? regionId,
    int? provinceId,
    int? communeId,
    String? neighborhood,
    double? gpsLatitude,
    double? gpsLongitude,
    double? gpsAltitude,
    double? gpsPrecision,
    String? accessRoadsPracticable,
    String? buildingType,
    int? roomCount,
    int? officeCountPerRoom,
    double? approximateArea,
    int? seatingCapacity,
    String? secureOpenings,
    String? guardSecurity,
    String? keepEquipmentAtNight,
    String? outdoorSpaceAvailable,
    String? toiletsAvailable,
    String? electricitySonabel,
    String? resinaInterconnected,
    double? internetMoovDown,
    double? internetMoovUp,
    double? internetOrangeDown,
    double? internetOrangeUp,
    double? internetTelecelDown,
    double? internetTelecelUp,
    List<String>? specificGroups,
    String? dominantLocalLanguages,
    String? specialObservations,
    String? centerPhotoPath,
    String? centerPhoto2Path,
    bool? isSynced,
  }) {
    return CentreModel(
      id: id ?? this.id,
      collectorName: collectorName ?? this.collectorName,
      collectionDate: collectionDate ?? this.collectionDate,
      centerName: centerName ?? this.centerName,
      regionId: regionId ?? this.regionId,
      provinceId: provinceId ?? this.provinceId,
      communeId: communeId ?? this.communeId,
      neighborhood: neighborhood ?? this.neighborhood,
      gpsLatitude: gpsLatitude ?? this.gpsLatitude,
      gpsLongitude: gpsLongitude ?? this.gpsLongitude,
      gpsAltitude: gpsAltitude ?? this.gpsAltitude,
      gpsPrecision: gpsPrecision ?? this.gpsPrecision,
      accessRoadsPracticable: accessRoadsPracticable ?? this.accessRoadsPracticable,
      buildingType: buildingType ?? this.buildingType,
      roomCount: roomCount ?? this.roomCount,
      officeCountPerRoom: officeCountPerRoom ?? this.officeCountPerRoom,
      approximateArea: approximateArea ?? this.approximateArea,
      seatingCapacity: seatingCapacity ?? this.seatingCapacity,
      secureOpenings: secureOpenings ?? this.secureOpenings,
      guardSecurity: guardSecurity ?? this.guardSecurity,
      keepEquipmentAtNight: keepEquipmentAtNight ?? this.keepEquipmentAtNight,
      outdoorSpaceAvailable: outdoorSpaceAvailable ?? this.outdoorSpaceAvailable,
      toiletsAvailable: toiletsAvailable ?? this.toiletsAvailable,
      electricitySonabel: electricitySonabel ?? this.electricitySonabel,
      resinaInterconnected: resinaInterconnected ?? this.resinaInterconnected,
      internetMoovDown: internetMoovDown ?? this.internetMoovDown,
      internetMoovUp: internetMoovUp ?? this.internetMoovUp,
      internetOrangeDown: internetOrangeDown ?? this.internetOrangeDown,
      internetOrangeUp: internetOrangeUp ?? this.internetOrangeUp,
      internetTelecelDown: internetTelecelDown ?? this.internetTelecelDown,
      internetTelecelUp: internetTelecelUp ?? this.internetTelecelUp,
      specificGroups: specificGroups ?? this.specificGroups,
      dominantLocalLanguages: dominantLocalLanguages ?? this.dominantLocalLanguages,
      specialObservations: specialObservations ?? this.specialObservations,
      centerPhotoPath: centerPhotoPath ?? this.centerPhotoPath,
      centerPhoto2Path: centerPhoto2Path ?? this.centerPhoto2Path,
      isSynced: isSynced ?? this.isSynced,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'collector_name': collectorName,
      'collection_date': collectionDate,
      'center_name': centerName,
      'region_id': regionId,
      'province_id': provinceId,
      'commune_id': communeId,
      'neighborhood': neighborhood,
      'gps_latitude': gpsLatitude,
      'gps_longitude': gpsLongitude,
      'gps_altitude': gpsAltitude,
      'gps_precision': gpsPrecision,
      'access_roads_practicable': accessRoadsPracticable,
      'building_type': buildingType,
      'room_count': roomCount,
      'office_count_per_room': officeCountPerRoom,
      'approximate_area': approximateArea,
      'seating_capacity': seatingCapacity,
      'secure_openings': secureOpenings,
      'guard_security': guardSecurity,
      'keep_equipment_at_night': keepEquipmentAtNight,
      'outdoor_space_available': outdoorSpaceAvailable,
      'toilets_available': toiletsAvailable,
      'electricity_sonabel': electricitySonabel,
      'resina_interconnected': resinaInterconnected,
      'internet_moov_down': internetMoovDown,
      'internet_moov_up': internetMoovUp,
      'internet_orange_down': internetOrangeDown,
      'internet_orange_up': internetOrangeUp,
      'internet_telecel_down': internetTelecelDown,
      'internet_telecel_up': internetTelecelUp,
      'specific_groups': jsonEncode(specificGroups),
      'dominant_local_languages': dominantLocalLanguages,
      'special_observations': specialObservations,
      'center_photo_path': centerPhotoPath,
      'center_photo2_path': centerPhoto2Path,
      'is_synced': isSynced ? 1 : 0,
    };
  }

  factory CentreModel.fromMap(Map<String, dynamic> map) {
    List<String> groups = [];
    if (map['specific_groups'] != null) {
      try {
        final decoded = jsonDecode(map['specific_groups'] as String);
        if (decoded is List) {
          groups = decoded.map((e) => e.toString()).toList();
        }
      } catch (_) {
        groups = [];
      }
    }

    return CentreModel(
      id: map['id'] as int?,
      collectorName: map['collector_name'] as String,
      collectionDate: map['collection_date'] as String,
      centerName: map['center_name'] as String,
      regionId: map['region_id'] as int,
      provinceId: map['province_id'] as int,
      communeId: map['commune_id'] as int,
      neighborhood: map['neighborhood'] as String,
      gpsLatitude: (map['gps_latitude'] as num).toDouble(),
      gpsLongitude: (map['gps_longitude'] as num).toDouble(),
      gpsAltitude: (map['gps_altitude'] as num).toDouble(),
      gpsPrecision: (map['gps_precision'] as num).toDouble(),
      accessRoadsPracticable: map['access_roads_practicable'] as String,
      buildingType: map['building_type'] as String,
      roomCount: map['room_count'] as int,
      officeCountPerRoom: map['office_count_per_room'] as int,
      approximateArea: (map['approximate_area'] as num).toDouble(),
      seatingCapacity: map['seating_capacity'] as int,
      secureOpenings: map['secure_openings'] as String,
      guardSecurity: map['guard_security'] as String,
      keepEquipmentAtNight: map['keep_equipment_at_night'] as String,
      outdoorSpaceAvailable: map['outdoor_space_available'] as String,
      toiletsAvailable: map['toilets_available'] as String,
      electricitySonabel: map['electricity_sonabel'] as String,
      resinaInterconnected: map['resina_interconnected'] as String,
      internetMoovDown: map['internet_moov_down'] != null ? (map['internet_moov_down'] as num).toDouble() : null,
      internetMoovUp: map['internet_moov_up'] != null ? (map['internet_moov_up'] as num).toDouble() : null,
      internetOrangeDown: map['internet_orange_down'] != null ? (map['internet_orange_down'] as num).toDouble() : null,
      internetOrangeUp: map['internet_orange_up'] != null ? (map['internet_orange_up'] as num).toDouble() : null,
      internetTelecelDown: map['internet_telecel_down'] != null ? (map['internet_telecel_down'] as num).toDouble() : null,
      internetTelecelUp: map['internet_telecel_up'] != null ? (map['internet_telecel_up'] as num).toDouble() : null,
      specificGroups: groups,
      dominantLocalLanguages: map['dominant_local_languages'] as String,
      specialObservations: map['special_observations'] as String,
      centerPhotoPath: map['center_photo_path'] as String?,
      centerPhoto2Path: map['center_photo2_path'] as String?,
      isSynced: (map['is_synced'] as int? ?? 0) == 1,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'collectorName': collectorName,
      'collectionDate': collectionDate,
      'centerName': centerName,
      'regionId': regionId,
      'provinceId': provinceId,
      'communeId': communeId,
      'neighborhood': neighborhood,
      'gpsLatitude': gpsLatitude,
      'gpsLongitude': gpsLongitude,
      'gpsAltitude': gpsAltitude,
      'gpsPrecision': gpsPrecision,
      'accessRoadsPracticable': accessRoadsPracticable,
      'buildingType': buildingType,
      'roomCount': roomCount,
      'officeCountPerRoom': officeCountPerRoom,
      'approximateArea': approximateArea,
      'seatingCapacity': seatingCapacity,
      'secureOpenings': secureOpenings,
      'guardSecurity': guardSecurity,
      'keepEquipmentAtNight': keepEquipmentAtNight,
      'outdoorSpaceAvailable': outdoorSpaceAvailable,
      'toiletsAvailable': toiletsAvailable,
      'electricitySonabel': electricitySonabel,
      'resinaInterconnected': resinaInterconnected,
      'internetMoovDown': internetMoovDown,
      'internetMoovUp': internetMoovUp,
      'internetOrangeDown': internetOrangeDown,
      'internetOrangeUp': internetOrangeUp,
      'internetTelecelDown': internetTelecelDown,
      'internetTelecelUp': internetTelecelUp,
      'specificGroups': specificGroups,
      'dominantLocalLanguages': dominantLocalLanguages,
      'specialObservations': specialObservations,
      'centerPhotoPath': centerPhotoPath,
      'centerPhoto2Path': centerPhoto2Path,
    };
  }

  factory CentreModel.fromJson(Map<String, dynamic> json) {
    List<String> groups = [];
    if (json['specificGroups'] != null) {
      if (json['specificGroups'] is List) {
        groups = (json['specificGroups'] as List).map((e) => e.toString()).toList();
      }
    }
    return CentreModel(
      id: json['id'] as int?,
      collectorName: json['collectorName'] as String? ?? '',
      collectionDate: json['collectionDate'] as String? ?? '',
      centerName: json['centerName'] as String? ?? '',
      regionId: json['regionId'] as int? ?? 0,
      provinceId: json['provinceId'] as int? ?? 0,
      communeId: json['communeId'] as int? ?? 0,
      neighborhood: json['neighborhood'] as String? ?? '',
      gpsLatitude: (json['gpsLatitude'] as num? ?? 0.0).toDouble(),
      gpsLongitude: (json['gpsLongitude'] as num? ?? 0.0).toDouble(),
      gpsAltitude: (json['gpsAltitude'] as num? ?? 0.0).toDouble(),
      gpsPrecision: (json['gpsPrecision'] as num? ?? 0.0).toDouble(),
      accessRoadsPracticable: json['accessRoadsPracticable'] as String? ?? 'Non',
      buildingType: json['buildingType'] as String? ?? '',
      roomCount: json['roomCount'] as int? ?? 0,
      officeCountPerRoom: json['officeCountPerRoom'] as int? ?? 0,
      approximateArea: (json['approximateArea'] as num? ?? 0.0).toDouble(),
      seatingCapacity: json['seatingCapacity'] as int? ?? 0,
      secureOpenings: json['secureOpenings'] as String? ?? 'Non',
      guardSecurity: json['guardSecurity'] as String? ?? 'Non',
      keepEquipmentAtNight: json['keepEquipmentAtNight'] as String? ?? 'Non',
      outdoorSpaceAvailable: json['outdoorSpaceAvailable'] as String? ?? 'Non',
      toiletsAvailable: json['toiletsAvailable'] as String? ?? 'Non',
      electricitySonabel: json['electricitySonabel'] as String? ?? 'Non',
      resinaInterconnected: json['resinaInterconnected'] as String? ?? 'Non',
      internetMoovDown: json['internetMoovDown'] != null ? (json['internetMoovDown'] as num).toDouble() : null,
      internetMoovUp: json['internetMoovUp'] != null ? (json['internetMoovUp'] as num).toDouble() : null,
      internetOrangeDown: json['internetOrangeDown'] != null ? (json['internetOrangeDown'] as num).toDouble() : null,
      internetOrangeUp: json['internetOrangeUp'] != null ? (json['internetOrangeUp'] as num).toDouble() : null,
      internetTelecelDown: json['internetTelecelDown'] != null ? (json['internetTelecelDown'] as num).toDouble() : null,
      internetTelecelUp: json['internetTelecelUp'] != null ? (json['internetTelecelUp'] as num).toDouble() : null,
      specificGroups: groups,
      dominantLocalLanguages: json['dominantLocalLanguages'] as String? ?? '',
      specialObservations: json['specialObservations'] as String? ?? '',
      centerPhotoPath: json['centerPhotoPath'] as String?,
      //centerPhoto2Path: json['centerPhoto2Path'] as String?,
      isSynced: json['isSynced'] as bool? ?? false,
    );
  }
}
