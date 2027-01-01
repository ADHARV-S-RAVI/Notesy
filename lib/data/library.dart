import 'package:sqflite/sqflite.dart';

String cleanName(String raw) => raw.trim().replaceAll(RegExp(r'\s+'), ' ');

class Subject {
  const Subject(this.id, this.name, this.color);
  final int id;
  final String name;
  final int color;
}

class Library {
  Library(this.db, this.owner);
  final Database db;
  final String owner;
  static Future<Database> open(DatabaseFactory factory, String path) =>
      factory.openDatabase(
        path,
        options: OpenDatabaseOptions(
          version: 1,
          onCreate: (db, _) async {
            await db.execute('''CREATE TABLE subjects(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        owner TEXT NOT NULL,
        name TEXT NOT NULL,
        normalized_name TEXT NOT NULL,
        color INTEGER NOT NULL CHECK(color BETWEEN 0 AND 5),
        UNIQUE(owner, normalized_name))''');
            await db.execute('''CREATE TABLE profiles(
        owner TEXT PRIMARY KEY NOT NULL,
        name TEXT NOT NULL,
        theme TEXT NOT NULL DEFAULT 'system')''');
          },
        ),
      );

  Future<({String name, String theme})> profile() async {
    final rows = await db.query(
      'profiles',
      where: 'owner=?',
      whereArgs: [owner],
    );
    if (rows.isEmpty) return (name: '', theme: 'system');
    return (
      name: rows.first['name'] as String,
      theme: rows.first['theme'] as String,
    );
  }

  Future<void> saveProfile(String raw, String theme) async {
    final name = cleanName(raw);
    if (name.isEmpty ||
        name.length > 40 ||
        !{'dark', 'light', 'system'}.contains(theme)) {
      throw const FormatException('Check your name and theme.');
    }
    await db.insert('profiles', {
      'owner': owner,
      'name': name,
      'theme': theme,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<Subject>> subjects() async {
    final rows = await db.query(
      'subjects',
      where: 'owner=?',
      whereArgs: [owner],
      orderBy: 'id DESC',
    );
    return rows
        .map(
          (r) =>
              Subject(r['id'] as int, r['name'] as String, r['color'] as int),
        )
        .toList();
  }

  Future<void> saveSubject(String raw, int color, {int? id}) async {
    final name = cleanName(raw);
    if (name.isEmpty || name.length > 60) {
      throw const FormatException('Enter a subject of up to 60 characters.');
    }
    final row = {
      'name': name,
      'normalized_name': name.toLowerCase(),
      'color': color,
    };
    try {
      if (id == null) {
        await db.insert('subjects', {'owner': owner, ...row});
      } else {
        await db.update(
          'subjects',
          row,
          where: 'owner=? AND id=?',
          whereArgs: [owner, id],
        );
      }
    } on DatabaseException catch (e) {
      if (e.isUniqueConstraintError()) {
        throw const FormatException(
          'You already have a subject with this name.',
        );
      }
      rethrow;
    }
  }

  Future<void> deleteSubject(int id) async {
    await db.delete(
      'subjects',
      where: 'owner=? AND id=?',
      whereArgs: [owner, id],
    );
  }
}
