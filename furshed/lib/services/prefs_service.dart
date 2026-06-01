import 'package:shared_preferences/shared_preferences.dart';

class PrefsService {
  static const _keyType = 'last_type';
  static const _keyId = 'last_id';
  static const _keyName = 'last_name';

  static Future<void> saveLastTarget({
    required String type,
    required String id,
    required String name,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await Future.wait([
      prefs.setString(_keyType, type),
      prefs.setString(_keyId, id),
      prefs.setString(_keyName, name),
    ]);
  }

  static Future<({String type, String id, String name})?> loadLastTarget() async {
    final prefs = await SharedPreferences.getInstance();
    final type = prefs.getString(_keyType);
    final id = prefs.getString(_keyId);
    if (type == null || id == null) return null;
    return (type: type, id: id, name: prefs.getString(_keyName) ?? '');
  }
}
