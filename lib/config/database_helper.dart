import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../model/centre_model.dart';

/// Gère uniquement la base de données locale des centres collectés.
/// Les données de référence (régions, provinces, communes) sont chargées
/// depuis les assets JSON directement en mémoire dans le contrôleur.
class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('datacollecte.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 2,
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    // Seule table locale : les centres d'enregistrement soumis
    await db.execute('''
      CREATE TABLE centres (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        collector_name TEXT NOT NULL,
        collection_date TEXT NOT NULL,
        center_name TEXT NOT NULL,
        region_id INTEGER NOT NULL,
        province_id INTEGER NOT NULL,
        commune_id INTEGER NOT NULL,
        neighborhood TEXT NOT NULL,
        gps_latitude REAL NOT NULL,
        gps_longitude REAL NOT NULL,
        gps_altitude REAL NOT NULL,
        gps_precision REAL NOT NULL,
        access_roads_practicable TEXT NOT NULL,
        building_type TEXT NOT NULL,
        room_count INTEGER NOT NULL,
        office_count_per_room INTEGER NOT NULL,
        approximate_area REAL NOT NULL,
        seating_capacity INTEGER NOT NULL,
        secure_openings TEXT NOT NULL,
        guard_security TEXT NOT NULL,
        keep_equipment_at_night TEXT NOT NULL,
        outdoor_space_available TEXT NOT NULL,
        toilets_available TEXT NOT NULL,
        electricity_sonabel TEXT NOT NULL,
        resina_interconnected TEXT NOT NULL,
        internet_moov_down REAL,
        internet_moov_up REAL,
        internet_orange_down REAL,
        internet_orange_up REAL,
        internet_telecel_down REAL,
        internet_telecel_up REAL,
        specific_groups TEXT NOT NULL,
        dominant_local_languages TEXT NOT NULL,
        special_observations TEXT NOT NULL,
        center_photo_path TEXT,
        center_photo2_path TEXT,
        is_synced INTEGER NOT NULL DEFAULT 0
      )
    ''');
  }

  Future<void> _upgradeDB(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('ALTER TABLE centres ADD COLUMN center_photo2_path TEXT');
    }
  }

  // --- Opérations CRUD sur les Centres ---

  /// Insère un nouveau centre localement (non synchronisé)
  Future<int> insertCentre(CentreModel centre) async {
    final db = await instance.database;
    return await db.insert('centres', centre.toMap());
  }

  /// Met à jour un centre local non encore synchronisé.
  /// Retourne 0 si le centre n'existe plus ou a été synchronisé entre-temps :
  /// le renvoyer créerait un doublon sur le serveur.
  Future<int> updateCentre(CentreModel centre) async {
    final db = await instance.database;
    return await db.update(
      'centres',
      centre.toMap(),
      where: 'id = ? AND is_synced = 0',
      whereArgs: [centre.id],
    );
  }

  /// Retourne tous les centres enregistrés localement (du plus récent au plus ancien)
  Future<List<CentreModel>> getCentres() async {
    final db = await instance.database;
    final maps = await db.query('centres', orderBy: 'id DESC');
    return maps.map((map) => CentreModel.fromMap(map)).toList();
  }

  /// Retourne uniquement les centres non encore synchronisés avec le serveur
  Future<List<CentreModel>> getUnsyncedCentres() async {
    final db = await instance.database;
    final maps = await db.query('centres', where: 'is_synced = 0');
    return maps.map((map) => CentreModel.fromMap(map)).toList();
  }

  /// Marque un centre comme synchronisé après un envoi API réussi
  Future<int> markAsSynced(int id) async {
    final db = await instance.database;
    return await db.update(
      'centres',
      {'is_synced': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Supprime un centre de la base locale
  Future<int> deleteCentre(int id) async {
    final db = await instance.database;
    return await db.delete(
      'centres',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
