import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// URL base del backend.
/// - Si pruebas en un emulador de Android, 10.0.2.2 apunta al localhost
///   de tu maquina (donde corre docker-compose).
/// - Si pruebas en un dispositivo fisico, cambia esto por la IP de tu
///   computadora en la red local, por ejemplo: http://192.168.1.50:3000
class ApiConfig {
  static const String baseUrl = 'http://10.0.2.2:3000/api';
}

/// Cifra la contraseña en el dispositivo ANTES de que salga por la red,
/// usando SHA-256. Asi, el texto plano de la contraseña nunca abandona
/// el telefono: lo unico que viaja por la red (y lo unico que el backend
/// llega a ver) es este hash, que ademas el servidor vuelve a proteger
/// con bcrypt antes de guardarlo en la base de datos (doble capa).
String _encryptPassword(String plainPassword) {
  final bytes = utf8.encode(plainPassword);
  return sha256.convert(bytes).toString();
}

class AuthService {
  AuthService._internal();
  static final AuthService instance = AuthService._internal();

  // flutter_secure_storage cifra los datos usando Keystore (Android) o
  // Keychain (iOS), por lo que el token JWT nunca se guarda en texto plano.
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  static const _tokenKey = 'auth_token';
  static const _usernameKey = 'auth_username';

  Future<String?> get token => _storage.read(key: _tokenKey);
  Future<String?> get username => _storage.read(key: _usernameKey);

  Future<bool> isLoggedIn() async {
    final t = await token;
    return t != null && t.isNotEmpty;
  }

  Future<void> register({
    required String username,
    required String email,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/auth/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'username': username,
        'email': email,
        'password': _encryptPassword(password),
      }),
    );

    if (response.statusCode != 201) {
      final body = jsonDecode(response.body);
      throw Exception(body['error'] ?? 'No se pudo registrar el usuario');
    }
  }

  Future<void> login({required String username, required String password}) async {
    final response = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'username': username, 'password': _encryptPassword(password)}),
    );

    final body = jsonDecode(response.body);

    if (response.statusCode != 200) {
      throw Exception(body['error'] ?? 'No se pudo iniciar sesion');
    }

    await _storage.write(key: _tokenKey, value: body['token']);
    await _storage.write(key: _usernameKey, value: body['user']['username']);
  }

  Future<void> logout() async {
    await _storage.delete(key: _tokenKey);
    await _storage.delete(key: _usernameKey);
  }
}
