import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecurePrefs {
  static final _storage = FlutterSecureStorage();

  // WRITE
  static Future<void> setString(String key, String value) async {
    await _storage.write(key: key, value: value);
  }

  static Future<void> setBool(String key, bool value) async {
    await _storage.write(key: key, value: value.toString());
  }

  // READ
  static Future<String?> getString(String key) async {
    return await _storage.read(key: key);
  }

  static Future<bool?> getBool(String key) async {
    final value = await _storage.read(key: key);
    if (value == null) return null;
    return value.toLowerCase() == 'true';
  }

  // DELETE
  static Future<void> remove(String key) async {
    await _storage.delete(key: key);
  }
  
  static Future<void> clearAll() async {
    await _storage.deleteAll();
  }
}