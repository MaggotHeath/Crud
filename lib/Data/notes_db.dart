import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../Models/note.dart';

//funcion general
class NotesDb {
    NotesDb._();

    static final NotesDb instance = NotesDb._();
    Database? _db;

    Future<Database> get database async{
    if(_db != null){
        return _db!;
    };
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'demo_crud.db');
    _db = await openDatabase(
        path,
        version: 1,
        onCreate: (db, version) async{
            await db.execute(''' CREATE TABLE notes(id INTEGER PRIMARY KEY AUTOINCREMENT,
                text TEXT NOT NULL, fecha DATE NOT NULL, categoria TEXT NOT NULL);'''
            );
        } ,
    );
    return _db!;
    }


//Funcion Crear

Future<int> create(Note n) async{
final db = await database;
return db.insert("notes", n.toMap()..remove("id"));
}

//Funcion Actualizar

Future<int> update(Note n) async{
final db = await database;
return db.update('notes',{'text':n.text, 'categoria':n.categoria, 'fecha':n.fecha}, where: 'id = ?', whereArgs: [n.id]);
}

//Delete
Future<int> delete(int id) async{
final db = await database;
return db.delete('notes', where: 'id = ?', whereArgs: [id]);
}

//Read

Future<List<Note>> readAll () async{
final db = await database;
final res = await db.query('notes', orderBy:'id DESC');
return res.map((e) => Note.fromMap(e)).toList();
}
}