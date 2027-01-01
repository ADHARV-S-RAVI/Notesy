import 'package:flutter/material.dart';
import 'data/library.dart';

class LibraryController extends ChangeNotifier {
  LibraryController(this._library);
  final Library _library;
  String name = '';
  ThemeMode mode = ThemeMode.system;
  List<Subject> subjects = const [];
  bool ready = false;
  bool failed = false;
  bool _closed = false;

  Future<void> load() async {
    try {
      final profile = await _library.profile();
      name = profile.name;
      mode = ThemeMode.values.byName(profile.theme);
      subjects = await _library.subjects();
      ready = true;
      failed = false;
    } catch (_) {
      failed = true;
    }
    if (!_closed) notifyListeners();
  }

  Future<void> setProfile(String value, ThemeMode theme) async {
    await _library.saveProfile(value, theme.name);
    name = cleanName(value);
    mode = theme;
    if (!_closed) notifyListeners();
  }

  Future<void> saveSubject(String name, int color, {int? id}) async {
    await _library.saveSubject(name, color, id: id);
    await _refresh();
  }

  Future<void> deleteSubject(int id) async {
    await _library.deleteSubject(id);
    await _refresh();
  }

  Future<void> _refresh() async {
    subjects = await _library.subjects();
    if (!_closed) notifyListeners();
  }

  @override
  void dispose() {
    _closed = true;
    super.dispose();
  }
}
