import 'sqlite.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notesy/data/library.dart';
import 'package:notesy/main.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  configureSqlite();
  late Database db;
  setUp(() async {
    db = await Library.open(databaseFactoryFfiNoIsolate, inMemoryDatabasePath);
  });
  tearDown(() async {
    await db.close();
  });
  Future<void> start(WidgetTester t, {double width = 390}) async {
    t.view.physicalSize = Size(width, 844);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    await t.pumpWidget(Notesy(db: db));
    await t.pumpAndSettle();
  }

  Future<void> tap(WidgetTester t, Finder f) async {
    await t.ensureVisible(f);
    await t.tap(f);
    await t.pumpAndSettle();
  }

  Finder nav(String label) => find.widgetWithText(NavigationDestination, label);
  testWidgets('onboarding, subject CRUD, search, navigation and theme', (
    t,
  ) async {
    await start(t);
    expect(find.text('Sign in or register'), findsNothing);
    await tap(t, find.text('Create library'));
    expect(find.text('Enter your name.'), findsOneWidget);
    await t.enterText(find.byType(TextField), 'Anu');
    await tap(t, find.text('Create library'));
    expect(find.text('Anu'), findsOneWidget);
    await tap(t, find.text('Add your first subject'));
    await t.enterText(find.byType(TextField).last, 'Maths');
    await tap(t, find.byTooltip('Mint'));
    await tap(t, find.text('Add subject'));
    expect(find.text('1 subject'), findsOneWidget);
    await tap(t, find.text('View all'));
    await t.enterText(find.byType(TextField).first, 'bio');
    await t.pumpAndSettle();
    expect(find.text('No matching subjects.'), findsOneWidget);
    await t.enterText(find.byType(TextField).first, '');
    await t.pumpAndSettle();
    await tap(t, find.text('Maths').hitTestable());
    await tap(t, find.byTooltip('Edit subject'));
    await t.enterText(find.byType(TextField).last, 'Calculus');
    await tap(t, find.text('Save changes'));
    expect(find.text('Calculus'), findsOneWidget);
    await tap(t, find.byTooltip('Delete subject'));
    await tap(t, find.text('Delete'));
    expect(find.text('Calculus'), findsNothing);
    await tap(t, nav('AI Search'));
    expect(find.textContaining('semantic search'), findsOneWidget);
    await tap(t, nav('Inbox'));
    expect(find.textContaining('inbox is empty'), findsOneWidget);
    await tap(t, nav('Settings'));
    await tap(t, find.text('Dark'));
    expect(Theme.of(t.element(find.text('Dark'))).brightness, Brightness.dark);
    await tap(t, nav('Home'));
    expect(find.text('0 subjects'), findsOneWidget);
  });

  testWidgets(
    'empty subjects, duplicate feedback, cancel delete and clear filter',
    (t) async {
      final repo = Library(db, 'device');
      await repo.saveProfile('Guest', 'light');
      await start(t, width: 320);
      await tap(t, nav('Subjects'));
      expect(
        find.textContaining('Add your first subject with'),
        findsOneWidget,
      );
      for (final name in ['Linear Algebra', 'linear   algebra']) {
        await tap(t, find.byTooltip('New subject').hitTestable());
        await t.enterText(find.byType(TextField).last, name);
        await tap(t, find.text('Add subject'));
      }
      expect(find.textContaining('already have a subject'), findsOneWidget);
      await t.enterText(find.byType(TextField).last, 'Analysis');
      await tap(t, find.text('Add subject'));
      await t.enterText(find.byType(TextField).first, 'absent');
      await t.pumpAndSettle();
      await tap(t, find.byTooltip('Clear search'));
      await tap(t, find.text('Analysis').hitTestable());
      await tap(t, find.byTooltip('Delete subject'));
      await tap(t, find.text('Cancel'));
      expect(find.text('Analysis'), findsOneWidget);
      expect((await repo.subjects()).length, 2);
    },
  );
  testWidgets('first Home frame uses the saved dark theme', (t) async {
    await Library(db, 'device').saveProfile('Guest', 'dark');
    await t.pumpWidget(Notesy(db: db));
    final home = find.text('My library');
    await t.pump();
    expect(home, findsOneWidget);
    expect(Theme.of(t.element(home)).brightness, Brightness.dark);
    await t.pumpAndSettle();
  });

  testWidgets('small display, long text, landscape, tablet and dark theme', (
    t,
  ) async {
    final repo = Library(db, 'device');
    await repo.saveProfile('A' * 40, 'dark');
    await repo.saveSubject('B' * 60, 4);
    t.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    await start(t, width: 320);
    for (final size in [
      const Size(320, 568),
      const Size(720, 360),
      const Size(1024, 768),
    ]) {
      t.view.physicalSize = size;
      await t.pumpAndSettle();
      for (final tab in [
        'Subjects',
        'AI Search',
        'Inbox',
        'Settings',
        'Home',
      ]) {
        await tap(t, nav(tab));
        expect(t.takeException(), isNull, reason: '$size $tab');
      }
    }
  });
  testWidgets(
    'failed database load offers a retry without showing stale data',
    (t) async {
      await db.close();
      await start(t);
      expect(find.text('Retry loading library'), findsOneWidget);
      await tap(t, find.text('Retry loading library'));
      expect(find.text('Retry loading library'), findsOneWidget);
    },
  );
}
