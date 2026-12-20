import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Comptes enregistrés localement sur le téléphone.
class AuthService {
  static const _usersKey = 'mr_users';
  static const _sessionKey = 'mr_session';

  static String _hash(String email, String pw) =>
      sha256.convert(utf8.encode('$email::$pw::medirappel')).toString();

  static Future<Map<String, dynamic>> _users() async {
    final p = await SharedPreferences.getInstance();
    final raw = p.getString(_usersKey);
    if (raw == null) return {};
    return Map<String, dynamic>.from(jsonDecode(raw) as Map);
  }

  /// Retourne un message d'erreur, ou null si tout est bon.
  static Future<String?> register(String nom, String email, String pw) async {
    final e = email.trim().toLowerCase();
    final users = await _users();
    if (users.containsKey(e)) return 'Cet email est déjà utilisé.';
    users[e] = {'nom': nom.trim(), 'hash': _hash(e, pw)};
    final p = await SharedPreferences.getInstance();
    await p.setString(_usersKey, jsonEncode(users));
    await p.setString(_sessionKey, e);
    return null;
  }

  static Future<String?> login(String email, String pw) async {
    final e = email.trim().toLowerCase();
    final u = (await _users())[e];
    if (u == null) return 'Aucun compte avec cet email.';
    if (u['hash'] != _hash(e, pw)) return 'Mot de passe incorrect.';
    final p = await SharedPreferences.getInstance();
    await p.setString(_sessionKey, e);
    return null;
  }

  static Future<String?> currentName() async {
    final p = await SharedPreferences.getInstance();
    final e = p.getString(_sessionKey);
    if (e == null) return null;
    final u = (await _users())[e];
    return u == null ? null : u['nom'] as String?;
  }

  static Future<void> logout() async {
    final p = await SharedPreferences.getInstance();
    await p.remove(_sessionKey);
  }
}
