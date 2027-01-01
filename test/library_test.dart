import 'sqlite.dart';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:notesy/data/library.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  configureSqlite();
  late Directory dir;
  late Database db;
  late Library local;
  setUp(() async {
    dir = await Directory.systemTemp.createTemp('notesy_test');
    db = await Library.open(databaseFactoryFfiNoIsolate, '${dir.path}/test.db');
    local = Library(db, 'device');
  });
  tearDown(() async {
    await db.close();
    await dir.delete(recursive: true);
  });
  test('profile, theme and subject survive a database reopen', () async {
    await local.saveProfile(' Anu ', 'dark');
    await local.saveSubject('  Machine   Learning ', 2);
    final path = db.path;
    await db.close();
    db = await Library.open(databaseFactoryFfiNoIsolate, path);
    final restored = Library(db, 'device');
    expect(await restored.profile(), (name: 'Anu', theme: 'dark'));
    expect((await restored.subjects()).single.name, 'Machine Learning');
    expect((await restored.subjects()).single.color, 2);
  });
  test('owners cannot list, change or remove each other’s records', () async {
    final other = Library(db, 'account');
    await local.saveSubject('Algebra', 1);
    await local.saveProfile('Sia', 'light');
    final id = (await local.subjects()).single.id;
    expect(await other.subjects(), isEmpty);
    expect((await other.profile()).name, isEmpty);
    await other.saveSubject('Algebra', 2);
    await other.saveSubject('Physics', 3, id: id);
    await other.deleteSubject(id);
    expect((await local.subjects()).single.name, 'Algebra');
    expect((await other.subjects()).single.color, 2);
  });
  test('normalization, validation, editing and deletion', () async {
    await expectLater(local.saveSubject('   ', 0), throwsFormatException);
    await expectLater(local.saveSubject('a' * 61, 0), throwsFormatException);
    await local.saveSubject('Data Structures', 3);
    await expectLater(
      local.saveSubject('data   STRUCTURES ', 0),
      throwsFormatException,
    );
    final id = (await local.subjects()).single.id;
    await local.saveSubject('Algorithms', 4, id: id);
    expect((await local.subjects()).single.name, 'Algorithms');
    await local.deleteSubject(id);
    expect(await local.subjects(), isEmpty);
  });

  test('fresh database initializes once with a blank device library', () async {
    expect(await db.getVersion(), 1);
    expect(await local.subjects(), isEmpty);
    expect(await local.profile(), (name: '', theme: 'system'));
    expect(
      (await db.rawQuery('PRAGMA integrity_check')).single.values.single,
      'ok',
    );
  });
  test(
    'failed updates leave existing names, colours and preferences intact',
    () async {
      await local.saveProfile('Anu', 'dark');
      await expectLater(
        local.saveProfile('  ', 'system'),
        throwsFormatException,
      );
      await expectLater(
        local.saveProfile('Anu', 'invalid'),
        throwsFormatException,
      );
      expect(await local.profile(), (name: 'Anu', theme: 'dark'));
      await local.saveSubject('Algorithms', 1);
      await local.saveSubject('Statistics', 2);
      final id = (await local.subjects()).first.id;
      await expectLater(
        local.saveSubject(' ALGORITHMS ', 3, id: id),
        throwsFormatException,
      );
      await expectLater(
        local.saveSubject('Unknown', 10, id: id),
        throwsA(isA<DatabaseException>()),
      );
      final first = (await local.subjects()).first;
      expect(first.name, 'Statistics');
      expect(first.color, 2);
      await local.deleteSubject(id);
      final path = db.path;
      await db.close();
      db = await Library.open(databaseFactoryFfiNoIsolate, path);
      expect(
        (await Library(db, 'device').subjects()).single.name,
        'Algorithms',
      );
    },
  );
}
