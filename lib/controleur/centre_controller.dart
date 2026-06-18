import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import '../config/database_helper.dart';
import '../model/region_model.dart';
import '../model/province_model.dart';
import '../model/commune_model.dart';
import '../model/centre_model.dart';

class CentreController extends ChangeNotifier {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;
  final ImagePicker _picker = ImagePicker();

  // Toutes les données de référence chargées une seule fois en mémoire
  List<RegionModel> regions = [];
  List<ProvinceModel> _allProvinces = [];
  List<CommuneModel> _allCommunes = [];

  // Listes filtrées affichées dans les dropdowns
  List<ProvinceModel> provinces = [];
  List<CommuneModel> communes = [];

  // Centres enregistrés localement
  List<CentreModel> localCentres = [];

  // Sélections du formulaire
  RegionModel? selectedRegion;
  ProvinceModel? selectedProvince;
  CommuneModel? selectedCommune;

  // Champs Formulaire Actuel
  File? centerPhoto1;
  File? centerPhoto2;
  double latitude = 0.0;
  double longitude = 0.0;
  double altitude = 0.0;
  double precision = 0.0;
  bool isFetchingGps = false;

  // État d'édition
  int? editingCentreId;

  // Sync / General Loading states
  bool isLoading = false;
  bool isSyncing = false;
  String syncMessage = '';

  /// Charge toutes les données de référence depuis les assets JSON
  /// et les centres locaux depuis SQLite.
  Future<void> loadInitialData() async {
    isLoading = true;
    notifyListeners();

    try {
      await _loadReferenceData();
      await refreshLocalCentres();
    } catch (e) {
      debugPrint('Erreur lors du chargement des données initiales: $e');
    }

    isLoading = false;
    notifyListeners();
  }
// getter pour vérifier si les coordonnées GPS sont valides (différentes de 0.0)
bool get hasValidGps {
  return latitude != 0.0 && longitude != 0.0;
}
  /// Lit les 3 fichiers JSON depuis les assets et peuple les listes en mémoire.
  Future<void> _loadReferenceData() async {
    // --- Régions ---
    final regionsJson = await rootBundle.loadString('assets/data/regions.json');
    final regionsData = jsonDecode(regionsJson) as Map<String, dynamic>;
    regions = (regionsData['regions'] as List)
        .map((e) => RegionModel.fromJson(e as Map<String, dynamic>))
        .toList();

    // --- Provinces ---
    final provincesJson = await rootBundle.loadString('assets/data/provinces.json');
    final provincesData = jsonDecode(provincesJson) as Map<String, dynamic>;
    _allProvinces = (provincesData['provinces'] as List)
        .map((e) => ProvinceModel.fromJson(e as Map<String, dynamic>))
        .toList();

    // --- Communes ---
    final communesJson = await rootBundle.loadString('assets/data/communes.json');
    final communesData = jsonDecode(communesJson) as Map<String, dynamic>;
    _allCommunes = (communesData['communes'] as List)
        .map((e) => CommuneModel.fromJson(e as Map<String, dynamic>))
        .toList();

    debugPrint(
      'Données de référence chargées : ${regions.length} régions, '
      '${_allProvinces.length} provinces, ${_allCommunes.length} communes.',
    );
  }

  /// Rafraîchit la liste des centres enregistrés localement.
  Future<void> refreshLocalCentres() async {
    localCentres = await _dbHelper.getCentres();
    notifyListeners();
  }

  /// Gère le changement de région : filtre les provinces associées.
  void onRegionChanged(RegionModel? region) {
    selectedRegion = region;
    selectedProvince = null;
    selectedCommune = null;
    provinces = [];
    communes = [];

    if (region != null) {
      provinces = _allProvinces
          .where((p) => p.regionId == region.id)
          .toList();
    }
    notifyListeners();
  }

  /// Gère le changement de province : filtre les communes associées.
  void onProvinceChanged(ProvinceModel? province) {
    selectedProvince = province;
    selectedCommune = null;
    communes = [];

    if (province != null) {
      communes = _allCommunes
          .where((c) => c.provinceId == province.id)
          .toList();
    }
    notifyListeners();
  }

  /// Gère le changement de commune.
  void onCommuneChanged(CommuneModel? commune) {
    selectedCommune = commune;
    notifyListeners();
  }

  /// Obtient les coordonnées GPS de l'appareil.
  Future<void> getGpsLocation() async {
    isFetchingGps = true;
    notifyListeners();

    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        throw 'Les services de localisation sont désactivés.';
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          throw 'Permissions GPS refusées.';
        }
      }

      if (permission == LocationPermission.deniedForever) {
        throw 'Permissions GPS refusées définitivement.';
      }

      Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          distanceFilter: 10,
        ),
      );

      latitude = position.latitude;
      longitude = position.longitude;
      altitude = position.altitude;
      precision = position.accuracy;
    } catch (e) {
      debugPrint('Erreur GPS: $e');
      rethrow;
    } finally {
      isFetchingGps = false;
      notifyListeners();
    }
  }

  /// Sélectionne ou capture une photo du centre.
  Future<void> pickImage(ImageSource source, {int index = 0}) async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (pickedFile != null) {
        final file = File(pickedFile.path);
        if (index == 0) {
          centerPhoto1 = file;
        } else {
          centerPhoto2 = file;
        }
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Erreur sélection image: $e');
    }
  }

  /// Réinitialise le formulaire après enregistrement.
  void clearForm() {
    selectedRegion = null;
    selectedProvince = null;
    selectedCommune = null;
    provinces = [];
    communes = [];
    latitude = 0.0;
    longitude = 0.0;
    altitude = 0.0;
    precision = 0.0;
    centerPhoto1 = null;
    centerPhoto2 = null;
    editingCentreId = null;
    notifyListeners();
  }

  /// Prépare le contrôleur pour l'édition d'un centre existant
  void loadCentreForEditing(CentreModel centre) {
    editingCentreId = centre.id;
    
    // Configurer la région
    try {
      selectedRegion = regions.firstWhere((r) => r.id == centre.regionId);
      provinces = _allProvinces.where((p) => p.regionId == selectedRegion!.id).toList();
    } catch (e) {
      selectedRegion = null;
    }

    // Configurer la province
    try {
      if (selectedRegion != null) {
        selectedProvince = provinces.firstWhere((p) => p.id == centre.provinceId);
        communes = _allCommunes.where((c) => c.provinceId == selectedProvince!.id).toList();
      }
    } catch (e) {
      selectedProvince = null;
    }

    // Configurer la commune
    try {
      if (selectedProvince != null) {
        selectedCommune = communes.firstWhere((c) => c.id == centre.communeId);
      }
    } catch (e) {
      selectedCommune = null;
    }

    // GPS & Photo
    latitude = centre.gpsLatitude;
    longitude = centre.gpsLongitude;
    altitude = centre.gpsAltitude;
    precision = centre.gpsPrecision;
    if (centre.centerPhotoPath != null) {
      centerPhoto1 = File(centre.centerPhotoPath!);
    } else {
      centerPhoto1 = null;
    }
    if (centre.centerPhoto2Path != null) {
      centerPhoto2 = File(centre.centerPhoto2Path!);
    } else {
      centerPhoto2 = null;
    }

    notifyListeners();
  }

  /// Enregistre un nouveau centre dans la base SQLite locale.
  Future<bool> saveCentreLocally({
    required String collectorName,
    required String collectionDate,
    required String centerName,
    required String neighborhood,
    required String accessRoadsPracticable,
    required String buildingType,
    required int roomCount,
    required int officeCountPerRoom,
    required double approximateArea,
    required int seatingCapacity,
    required String secureOpenings,
    required String guardSecurity,
    required String keepEquipmentAtNight,
    required String outdoorSpaceAvailable,
    required String toiletsAvailable,
    required String electricitySonabel,
    required String resinaInterconnected,
    double? internetMoovDown,
    double? internetMoovUp,
    double? internetOrangeDown,
    double? internetOrangeUp,
    double? internetTelecelDown,
    double? internetTelecelUp,
    required List<String> specificGroups,
    required String dominantLocalLanguages,
    required String specialObservations,
  }) async {
    if (selectedRegion == null || selectedProvince == null || selectedCommune == null) {
      return false;
    }

    final newCentre = CentreModel(
      id: editingCentreId,
      collectorName: collectorName,
      collectionDate: collectionDate,
      centerName: centerName,
      regionId: selectedRegion!.id,
      provinceId: selectedProvince!.id,
      communeId: selectedCommune!.id,
      neighborhood: neighborhood,
      gpsLatitude: latitude,
      gpsLongitude: longitude,
      gpsAltitude: altitude,
      gpsPrecision: precision,
      accessRoadsPracticable: accessRoadsPracticable,
      buildingType: buildingType,
      roomCount: roomCount,
      officeCountPerRoom: officeCountPerRoom,
      approximateArea: approximateArea,
      seatingCapacity: seatingCapacity,
      secureOpenings: secureOpenings,
      guardSecurity: guardSecurity,
      keepEquipmentAtNight: keepEquipmentAtNight,
      outdoorSpaceAvailable: outdoorSpaceAvailable,
      toiletsAvailable: toiletsAvailable,
      electricitySonabel: electricitySonabel,
      resinaInterconnected: resinaInterconnected,
      internetMoovDown: internetMoovDown,
      internetMoovUp: internetMoovUp,
      internetOrangeDown: internetOrangeDown,
      internetOrangeUp: internetOrangeUp,
      internetTelecelDown: internetTelecelDown,
      internetTelecelUp: internetTelecelUp,
      specificGroups: specificGroups,
      dominantLocalLanguages: dominantLocalLanguages,
      specialObservations: specialObservations,
      centerPhotoPath: centerPhoto1?.path,
      centerPhoto2Path: centerPhoto2?.path,
      isSynced: false,
    );

    try {
      if (editingCentreId != null) {
      //  await DatabaseHelper.instance.updateCentre(newCentre);
      } else {
        await DatabaseHelper.instance.insertCentre(newCentre);
      }
      
      // Mettre à jour la liste en mémoire pour l'affichage
      await refreshLocalCentres();
      clearForm();
      return true;
    } catch (e) {
      debugPrint('Erreur lors de la sauvegarde locale: $e');
      return false;
    }
  }

  /// Synchronise les centres non encore envoyés avec l'API distante.
  Future<Map<String, dynamic>> syncCentresWithServer() async {
    isSyncing = true;
    syncMessage = 'Recherche des données non synchronisées...';
    notifyListeners();

    final unsynced = await _dbHelper.getUnsyncedCentres();
    if (unsynced.isEmpty) {
      isSyncing = false;
      syncMessage = 'Toutes les données sont déjà synchronisées !';
      notifyListeners();
      return {'success': true, 'syncedCount': 0, 'message': 'Tout est à jour.'};
    }

    int successCount = 0;
    int failCount = 0;

    // Endpoint API — à remplacer par l'URL réelle de production
    const String syncUrl = 'https://api.wuri-datacollecte.gov.bf/centres/sync';

    for (var centre in unsynced) {
      try {
        syncMessage = 'Synchronisation de : ${centre.centerName}...';
        notifyListeners();

        final Map<String, dynamic> body = centre.toJson();

        http.Response response;
        if (centre.centerPhotoPath != null && File(centre.centerPhotoPath!).existsSync()) {
          var request = http.MultipartRequest('POST', Uri.parse(syncUrl));
          body.forEach((key, value) {
            if (value != null) {
              request.fields[key] = value.toString();
            }
          });
          if (centre.centerPhotoPath != null && File(centre.centerPhotoPath!).existsSync()) {
            request.files.add(
              await http.MultipartFile.fromPath('centerPhoto', centre.centerPhotoPath!),
            );
          }
          if (centre.centerPhoto2Path != null && File(centre.centerPhoto2Path!).existsSync()) {
            request.files.add(
              await http.MultipartFile.fromPath('centerPhoto2', centre.centerPhoto2Path!),
            );
          }
          final streamedResponse = await request.send().timeout(const Duration(seconds: 15));
          response = await http.Response.fromStream(streamedResponse);
        } else {
          response = await http.post(
            Uri.parse(syncUrl),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          ).timeout(const Duration(seconds: 15));
        }

        if (response.statusCode == 200 || response.statusCode == 201) {
          await _dbHelper.markAsSynced(centre.id!);
          successCount++;
        } else {
          failCount++;
          debugPrint('Échec sync centre ${centre.id} — statut: ${response.statusCode}');
        }
      } catch (e) {
        failCount++;
        debugPrint('Erreur réseau centre ${centre.id}: $e');
      }
    }

    await refreshLocalCentres();
    isSyncing = false;

    if (failCount == 0) {
      syncMessage = 'Synchronisation réussie ($successCount centre(s) synchronisé(s)).';
      notifyListeners();
      return {'success': true, 'syncedCount': successCount, 'message': syncMessage};
    } else if (successCount > 0) {
      syncMessage = 'Synchronisation partielle : $successCount réussis, $failCount échoués.';
      notifyListeners();
      return {'success': false, 'syncedCount': successCount, 'message': syncMessage};
    } else {
      syncMessage = 'Échec de la synchronisation. Vérifiez votre connexion.';
      notifyListeners();
      return {'success': false, 'syncedCount': 0, 'message': syncMessage};
    }
  }

  /// Supprime un centre de la base locale.
  Future<void> deleteLocalRecord(int id) async {
    await _dbHelper.deleteCentre(id);
    await refreshLocalCentres();
  }
}
