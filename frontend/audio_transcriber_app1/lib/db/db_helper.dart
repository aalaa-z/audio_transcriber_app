import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import '../models/transcription_record.dart';

class DBHelper {
  static Database? _db;

  static Future<Database> get db async {
    if (_db != null) return _db!;
    _db = await initDB();
    return _db!;
  }

  static Future<Database> initDB() async {
    final documentsDir = await getApplicationDocumentsDirectory();
    final path = join(documentsDir.path, 'transcriptions.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: (Database db, int version) async {
        await db.execute('''
          CREATE TABLE records (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
             name TEXT,
            transcription TEXT,
            summary TEXT,
            date TEXT
          )
        ''');
      },
    );
  }

  static Future<int> insertRecord(TranscriptionRecord record) async {
    final dbClient = await db;
    return await dbClient.insert('records', record.toMap());
  }

  

  static Future<List<TranscriptionRecord>> getRecords() async {
    final dbClient = await db;
    final List<Map<String, dynamic>> maps = await dbClient.query(
      'records',
      orderBy: 'id DESC', // الأحدث أولاً
    );

    return maps.map((map) => TranscriptionRecord.fromMap(map)).toList();
  }

  static Future<int> updateRecord(TranscriptionRecord record) async {
    final dbClient = await db;
    return await dbClient.update(
      'records',
      record.toMap(),
      where: 'id = ?',
      whereArgs: [record.id],
    );
  }

  static Future<int> deleteRecord(int id) async {
    final dbClient = await db;
    return await dbClient.delete(
      'records',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
