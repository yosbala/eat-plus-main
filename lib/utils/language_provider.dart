import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LanguageProvider extends ChangeNotifier {
  Locale _appLocale = const Locale('en');

  Locale get appLocale => _appLocale;

  LanguageProvider() {
    _loadStoredLanguage();
  }

  Future<void> _loadStoredLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    String? languageCode = prefs.getString('language_code');
    if (languageCode != null) {
      _appLocale = Locale(languageCode);
      notifyListeners();
    }
  }

  Future<void> changeLanguage(Locale type) async {
    if (_appLocale == type) return;
    
    _appLocale = type;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('language_code', type.languageCode);
    notifyListeners();
  }
}