// Run explicitly with flutter test tool/screenshots.dart on a development machine.
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notesy/data/library.dart';
import 'package:notesy/main.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import '../test/sqlite.dart';

void main() {
  configureSqlite();
  late Database db;
  setUp(() async {
    db = await Library.open(databaseFactoryFfiNoIsolate, inMemoryDatabasePath);
    final dir =
        '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts';
    final roboto = FontLoader('Roboto');
    for (final weight in ['Regular', 'Medium', 'Bold', 'Black']) {
      roboto.addFont(
        Future.value(
          ByteData.sublistView(
            File('$dir/Roboto-$weight.ttf').readAsBytesSync(),
          ),
        ),
      );
    }
    await roboto.load();
    await (FontLoader('MaterialIcons')..addFont(
          Future.value(
            ByteData.sublistView(
              File('$dir/MaterialIcons-Regular.otf').readAsBytesSync(),
            ),
          ),
        ))
        .load();
  });
  tearDown(() async {
    await db.close();
  });
  testWidgets('render onboarding and home with test data', (t) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(390, 844);
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    final key = GlobalKey();
    Future<void> render(String label) async {
      await t.pumpWidget(
        RepaintBoundary(
          key: key,
          child: Notesy(key: ValueKey(label), db: db),
        ),
      );
      await t.pumpAndSettle();
      final boundary =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      await t.runAsync(() async {
        final image = await boundary.toImage(pixelRatio: 2);
        final data = await image.toByteData(format: ui.ImageByteFormat.png);
        await Directory('docs').create(recursive: true);
        await File('docs/$label.png').writeAsBytes(data!.buffer.asUint8List());
        image.dispose();
      });
    }

    await render('welcome');
    final library = Library(db, 'device');
    await library.saveProfile('Anu', 'light');
    await library.saveSubject('Data Structures', 3);
    await library.saveSubject('Cloud Computing', 2);
    await library.saveSubject('Statistics', 1);
    await library.saveSubject('Machine Learning', 0);
    await render('home');
  });
}
