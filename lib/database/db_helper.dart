import '../model/mahasiswa.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite/sqlite_api.dart';
import 'package:path/path.dart';
        
class DbHelper {
    static final DbHelper _instance = DbHelper._internal();
    static Database? _database;
        
    //inisialisasi beberapa variabel yang dibutuhkan
    final String tableName = 'tableMahasiswa';
    final String columnId = 'id';
    final String columnNomor = 'nomor';
    final String columnNama = 'nama';
    final String columnTlahir = 'tlahir';
    final String columnJkelamin = 'jkelamin';
    final String columnAlamat = 'alamat';
        
    DbHelper._internal();
    factory DbHelper() => _instance;
        
    //cek apakah database ada
    Future<Database?> get _db  async {
        if (_database != null) {
            return _database;
        }
        _database = await _initDb();
        return _database;
    }
        
    Future<Database?> _initDb() async {
        String databasePath = await getDatabasesPath();
        String path = join(databasePath, 'mahasiswa.db');
        
        return await openDatabase(path, version: 1, onCreate: _onCreate);
    }
        
   
 //membuat tabel dan field-fieldnya
    Future<void> _onCreate(Database db, int version) async {
        var sql = "CREATE TABLE $tableName($columnId INTEGER PRIMARY KEY, "
            "$columnNomor INTEGER,"  // Changed from TEXT to INTEGER
            "$columnNama TEXT,"
            "$columnTlahir TEXT,"
            "$columnJkelamin TEXT,"
            "$columnAlamat TEXT)";
             await db.execute(sql);
    }
        
    //insert ke database
    Future<int?> saveMahasiswa(Mahasiswa mahasiswa) async {
        var dbClient = await _db;
        return await dbClient!.insert(tableName, mahasiswa.toMap());
    }

    //read database
    Future<List?> getAllMahasiswa() async {
        var dbClient = await _db;
        var result = await dbClient!.query(tableName, columns: [
            columnId,
            columnNomor,
            columnNama,
            columnTlahir,
            columnJkelamin,
            columnAlamat
        ]);
        
        return result.toList();
    }
        
    //update database
    Future<int?> updateMahasiswa(Mahasiswa mahasiswa) async {
        var dbClient = await _db;
        return await dbClient!.update(tableName, mahasiswa.toMap(), where: '$columnId = ?', whereArgs: [mahasiswa.id]);
    }
        
    //hapus database
    Future<int?> deleteMahasiswa(int id) async {
        var dbClient = await _db;
        return await dbClient!.delete(tableName, where: '$columnId = ?', whereArgs: [id]);
    }
}