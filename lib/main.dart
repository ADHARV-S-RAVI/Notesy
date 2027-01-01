import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'data/account.dart';
import 'data/library.dart';
import 'library_controller.dart';
import 'ui/design.dart';
import 'ui/profile.dart';
import 'ui/shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    final db = await Library.open(databaseFactory, 'notesy.db');
    Accounts? accounts;
    bool configError = false;
    try {
      accounts = await SupabaseAccounts.configure();
    } catch (_) {
      configError = true;
    }
    runApp(Notesy(db: db, accounts: accounts, configError: configError));
  } catch (_) {
    runApp(
      MaterialApp(
        theme: theme(Brightness.light),
        home: Scaffold(
          body: Center(
            child: FilledButton(
              onPressed: main,
              child: const Text('Retry opening library'),
            ),
          ),
        ),
      ),
    );
  }
}

class Notesy extends StatelessWidget {
  const Notesy({
    super.key,
    required this.db,
    this.accounts,
    this.configError = false,
  });
  final Database db;
  final Accounts? accounts;
  final bool configError;
  @override
  Widget build(BuildContext context) => StreamBuilder<Identity?>(
    stream: accounts?.changes,
    initialData: accounts?.current,
    builder: (context, snapshot) {
      final user = snapshot.hasError ? accounts?.current : snapshot.data;
      final owner = user?.id ?? 'device';
      return _Scope(
        key: ValueKey(owner),
        library: Library(db, owner),
        accounts: accounts,
        user: user,
        configError: configError || snapshot.hasError,
      );
    },
  );
}

class _Scope extends StatefulWidget {
  const _Scope({
    super.key,
    required this.library,
    required this.accounts,
    required this.user,
    required this.configError,
  });
  final Library library;
  final Accounts? accounts;
  final Identity? user;
  final bool configError;
  @override
  State<_Scope> createState() => _ScopeState();
}

class _ScopeState extends State<_Scope> {
  late final model = LibraryController(widget.library)..load();
  @override
  void dispose() {
    model.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: model,
    builder: (context, _) => MaterialApp(
      // Start with the stored theme instead of animating from the loading screen.
      key: ValueKey(model.ready),
      title: 'Notesy',
      debugShowCheckedModeBanner: false,
      theme: theme(Brightness.light),
      darkTheme: theme(Brightness.dark),
      themeMode: model.mode,
      home: model.failed
          ? Scaffold(
              body: Center(
                child: FilledButton(
                  onPressed: model.load,
                  child: const Text('Retry loading library'),
                ),
              ),
            )
          : !model.ready
          ? const Scaffold(body: Center(child: CircularProgressIndicator()))
          : model.name.isEmpty
          ? Welcome(
              model: model,
              accounts: widget.accounts,
              user: widget.user,
              configError: widget.configError,
            )
          : Shell(
              model: model,
              accounts: widget.accounts,
              user: widget.user,
              configError: widget.configError,
            ),
    ),
  );
}
