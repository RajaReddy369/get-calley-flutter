import 'package:shared_preferences/shared_preferences.dart';
import '../core/constants/app_constants.dart';
import '../models/user_model.dart';

class StorageService {
  final SharedPreferences _prefs;

  StorageService(this._prefs);

  static Future<StorageService> init() async {
    final prefs = await SharedPreferences.getInstance();
    return StorageService(prefs);
  }

  // Language
  Future<void> saveLanguage(LanguageOption language) async {
    await _prefs.setString(AppConstants.prefLanguageCode, language.code);
    await _prefs.setString(AppConstants.prefLanguageName, language.name);
  }

  String? getSelectedLanguageCode() {
    return _prefs.getString(AppConstants.prefLanguageCode);
  }

  String getSelectedLanguageName() {
    return _prefs.getString(AppConstants.prefLanguageName) ?? 'English';
  }

  bool get hasSelectedLanguage =>
      _prefs.containsKey(AppConstants.prefLanguageCode);

  // User Session
  Future<void> saveUser(UserModel user) async {
    await _prefs.setString(AppConstants.prefUserId, user.id);
    await _prefs.setString(AppConstants.prefUserName, user.name);
    await _prefs.setString(AppConstants.prefUserEmail, user.email);
    if (user.phone.isNotEmpty) {
      await _prefs.setString(AppConstants.prefUserPhone, user.phone);
    }
    if (user.token != null && user.token!.isNotEmpty) {
      await _prefs.setString(AppConstants.prefAuthToken, user.token!);
    }
  }

  UserModel? getSavedUser() {
    final id = _prefs.getString(AppConstants.prefUserId);
    final name = _prefs.getString(AppConstants.prefUserName);
    final email = _prefs.getString(AppConstants.prefUserEmail);
    if (id == null || name == null || email == null) return null;

    return UserModel(
      id: id,
      name: name,
      email: email,
      phone: _prefs.getString(AppConstants.prefUserPhone) ?? '',
      token: _prefs.getString(AppConstants.prefAuthToken),
    );
  }

  String? getAuthToken() {
    return _prefs.getString(AppConstants.prefAuthToken);
  }

  Future<void> clearUserSession() async {
    await _prefs.remove(AppConstants.prefUserId);
    await _prefs.remove(AppConstants.prefUserName);
    await _prefs.remove(AppConstants.prefUserEmail);
    await _prefs.remove(AppConstants.prefUserPhone);
    await _prefs.remove(AppConstants.prefAuthToken);
  }

  Future<void> clearAll() async {
    await _prefs.clear();
  }
}
