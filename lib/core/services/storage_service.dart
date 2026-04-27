// ═══════════════════════════════════════════════════════
//  Storage Service — SharedPreferences + SecureStorage
// ═══════════════════════════════════════════════════════

import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../constants/app_constants.dart';
import '../../data/models/models.dart';

class StorageService {
  final SharedPreferences _prefs;
  final FlutterSecureStorage _secure;

  StorageService._({
    required SharedPreferences prefs,
    FlutterSecureStorage? secure,
  })  : _prefs = prefs,
        _secure = secure ?? const FlutterSecureStorage();

  static Future<StorageService> init() async {
    final prefs = await SharedPreferences.getInstance();
    return StorageService._(prefs: prefs);
  }

  // ── Token Management ──────────────────────────────────
  Future<void> saveToken(String token) async {
    await _secure.write(key: AppConstants.tokenKey, value: token);
  }

  Future<String?> getToken() async {
    return await _secure.read(key: AppConstants.tokenKey);
  }

  Future<void> saveRefreshToken(String token) async {
    await _secure.write(key: AppConstants.refreshTokenKey, value: token);
  }

  Future<String?> getRefreshToken() async {
    return await _secure.read(key: AppConstants.refreshTokenKey);
  }

  Future<void> clearTokens() async {
    await _secure.delete(key: AppConstants.tokenKey);
    await _secure.delete(key: AppConstants.refreshTokenKey);
  }

  // ── User Data ─────────────────────────────────────────
  Future<void> saveUser(UserModel user) async {
    await _prefs.setString(AppConstants.userKey, jsonEncode(user.toJson()));
  }

  UserModel? getUser() {
    final str = _prefs.getString(AppConstants.userKey);
    if (str == null) return null;
    try {
      return UserModel.fromJson(jsonDecode(str));
    } catch (_) {
      return null;
    }
  }

  Future<void> clearUser() async {
    await _prefs.remove(AppConstants.userKey);
  }

  // ── App Settings ──────────────────────────────────────
  Future<void> setLanguage(String lang) async {
    await _prefs.setString(AppConstants.langKey, lang);
  }

  String getLanguage() {
    return _prefs.getString(AppConstants.langKey) ?? 'ar';
  }

  // ── Clear All ─────────────────────────────────────────
  Future<void> clearAll() async {
    await clearTokens();
    await _prefs.clear();
  }
}
