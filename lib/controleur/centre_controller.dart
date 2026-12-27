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
import '../config/api_config.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:path_provider/path_provider.dart';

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
  /// Télécharge les données géographiques depuis l'API et les stocke localement
  Future<void> downloadGeoData(String token) async {
    try {
      final response = await http.get(
        Uri.parse(ApiConfig.geoUrl),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        
        List<Map<String, dynamic>> flatRegions = [];
        List<Map<String, dynamic>> flatProvinces = [];
        List<Map<String, dynamic>> flatCommunes = [];

        for (var r in data) {
          flatRegions.add({'id': r['id'], 'name': r['name']});
          if (r['provinces'] != null) {
            for (var p in r['provinces']) {
              flatProvinces.add({'id': p['id'], 'region_id': r['id'], 'name': p['name']});
              if (p['communes'] != null) {
                for (var c in p['communes']) {
                  flatCommunes.add({'id': c['id'], 'province_id': p['id'], 'name': c['name']});
                }
              }
            }
          }
        }

        final Map<String, dynamic> localData = {
          'regions': flatRegions,
          'provinces': flatProvinces,
          'communes': flatCommunes,
        };

        final dir = await getApplicationDocumentsDirectory();
        final file = File('${dir.path}/geo_data.json');
        await file.writeAsString(jsonEncode(localData));
        
        // Mettre à jour la mémoire
        regions = flatRegions.map((e) => RegionModel.fromJson(e)).toList();
        _allProvinces = flatProvinces.map((e) => ProvinceModel.fromJson(e)).toList();
        _allCommunes = flatCommunes.map((e) => CommuneModel.fromJson(e)).toList();
        
        notifyListeners();
        debugPrint('Données géo téléchargées et sauvegardées avec succès.');
      } else {
        debugPrint('Erreur de téléchargement géo: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Erreur réseau lors du téléchargement géo: $e');
    }
  }

  /// Lit les fichiers JSON locaux ou depuis les assets
  Future<void> _loadReferenceData() async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final file = File('${dir.path}/geo_data.json');
      
      if (await file.exists()) {
        final content = await file.readAsString();
        final data = jsonDecode(content) as Map<String, dynamic>;
        
        regions = (data['regions'] as List).map((e) => RegionModel.fromJson(e as Map<String, dynamic>)).toList();
        _allProvinces = (data['provinces'] as List).map((e) => ProvinceModel.fromJson(e as Map<String, dynamic>)).toList();
        _allCommunes = (data['communes'] as List).map((e) => CommuneModel.fromJson(e as Map<String, dynamic>)).toList();
        
        debugPrint('Données Géo chargées depuis le cache local (API).');
        return;
      } else {
        debugPrint('Aucun cache Géo trouvé. Une connexion Internet est requise au premier lancement.');
      }
    } catch (e) {
      debugPrint('Erreur de lecture du cache Géo : $e');
    }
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
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 60,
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
        // Une modification pendant l'envoi serait marquée synchronisée sans l'être
        if (isSyncing) return false;
        final updated = await DatabaseHelper.instance.updateCentre(newCentre);
        if (updated == 0) return false;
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

    // Récupérer le token
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');
    if (token == null || token.isEmpty) {
      isSyncing = false;
      syncMessage = 'Vous devez être connecté pour synchroniser.';
      notifyListeners();
      return {'success': false, 'syncedCount': 0, 'message': 'Non authentifié.'};
    }

    int successCount = 0;
    int failCount = 0;
    bool authError = false;

    final String syncUrl = ApiConfig.syncCentresUrl;

    for (var centre in unsynced) {
      try {
        syncMessage = 'Synchronisation de : ${centre.centerName}...';
        notifyListeners();

        final Map<String, dynamic> body = centre.toJson();

        // Encoder les photos en base64 pour éviter le multipart
        // (le proxy/WAF externe bloque les requêtes multipart)
        if (centre.centerPhotoPath != null && File(centre.centerPhotoPath!).existsSync()) {
          final bytes = await File(centre.centerPhotoPath!).readAsBytes();
          body['centerPhotoBase64'] = base64Encode(bytes);
        }
        if (centre.centerPhoto2Path != null && File(centre.centerPhoto2Path!).existsSync()) {
          final bytes = await File(centre.centerPhoto2Path!).readAsBytes();
          body['centerPhoto2Base64'] = base64Encode(bytes);
        }

        // Toujours envoyer en JSON (jamais en multipart)
        final response = await http.post(
          Uri.parse(syncUrl),
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
            'Authorization': 'Bearer $token',
          },
          body: jsonEncode(body),
        ).timeout(const Duration(seconds: 120));

        debugPrint('=== SYNC RESPONSE ===');
        debugPrint('Status: ${response.statusCode}');
        debugPrint('Headers: ${response.headers}');
        debugPrint('Body: ${response.body}');
        debugPrint('URL: $syncUrl');
        debugPrint('=====================');

        if (response.statusCode == 200 || response.statusCode == 201) {
          await _dbHelper.markAsSynced(centre.id!);
          successCount++;
        } else if (response.statusCode == 401) {
          authError = true;
          break; // Token invalide ou expiré, on arrête la boucle
        } else {
          failCount++;
          debugPrint('Échec sync centre ${centre.id} — statut: ${response.statusCode}');
          debugPrint('Réponse serveur: ${response.body}');
        }
      } catch (e) {
        failCount++;
        debugPrint('Erreur réseau centre ${centre.id}: $e');
        // Afficher l'erreur exacte à l'utilisateur pour le débogage
        syncMessage = 'Erreur technique: $e';
        isSyncing = false;
        await refreshLocalCentres();
        return {'success': false, 'syncedCount': 0, 'message': syncMessage};
      }
    }

    await refreshLocalCentres();
    isSyncing = false;

    if (authError) {
      syncMessage = 'Votre session a expiré. Veuillez vous reconnecter.';
      notifyListeners();
      return {'success': false, 'syncedCount': successCount, 'message': syncMessage};
    }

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
