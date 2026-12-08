import 'package:shared_preferences/shared_preferences.dart';

class CollectionService {
  static const String _storageKey = 'collected_dishes';

  final SharedPreferencesAsync _prefs = SharedPreferencesAsync();

  Future<Set<String>> loadCollection() async {
    final ids = await _prefs.getStringList(_storageKey);

    return (ids ?? <String>[]).toSet();
  }

  Future<void> saveCollection(Set<String> ids) async {
    await _prefs.setStringList(_storageKey, ids.toList());
  }
}
