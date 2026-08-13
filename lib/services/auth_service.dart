import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/usuario_sesion.dart';

/// Maneja el login por PIN, y guarda SOLO el token de sesión (nunca el PIN)
/// usando flutter_secure_storage, que en Android cifra los datos apoyándose
/// en el Keystore del sistema — no es texto plano en un archivo cualquiera.
class AuthService {
  static const String baseUrl = "http://10.0.2.2:8080/api";
  static const _storage = FlutterSecureStorage();
  static const _tokenKey = "safemotion_token";

  static Future<AuthResultado> login(String pin) async {
    try {
      final res = await http
          .post(
            Uri.parse("$baseUrl/auth/login"),
            headers: {"Content-Type": "application/json"},
            body: jsonEncode({"pin": pin}),
          )
          .timeout(const Duration(seconds: 6));

      final body = jsonDecode(res.body);

      if (res.statusCode != 200) {
        return AuthResultado(exito: false, mensaje: body["mensaje"] ?? "PIN incorrecto");
      }

      final token = body["token"] as String;
      final usuario = UsuarioSesion.fromJson(body["usuario"]);

      await _storage.write(key: _tokenKey, value: token);

      return AuthResultado(exito: true, token: token, usuario: usuario);
    } catch (e, st) {
      // DEBUG: esto imprime el error REAL en la consola (Debug Console de
      // VS Code / Android Studio), en vez de tragárselo en silencio.
      debugPrint("❌ AuthService.login error: $e");
      debugPrint("$st");
      return AuthResultado(exito: false, mensaje: "No se pudo conectar con el backend");
    }
  }

  static Future<void> logout() async {
    final token = await _storage.read(key: _tokenKey);
    if (token != null) {
      try {
        await http.post(
          Uri.parse("$baseUrl/auth/logout"),
          headers: {"Authorization": token},
        ).timeout(const Duration(seconds: 4));
      } catch (_) {
        // Si no hay conexión, igual borramos la sesión localmente.
      }
    }
    await _storage.delete(key: _tokenKey);
  }

  /// Se llama al abrir la app: si hay un token guardado, valida contra el
  /// backend que siga siendo válido (sesión administrada correctamente,
  /// no solo "recordada" localmente sin verificar).
  static Future<AuthResultado> sesionGuardada() async {
    final token = await _storage.read(key: _tokenKey);
    if (token == null) return AuthResultado(exito: false, mensaje: "Sin sesión");

    try {
      final res = await http
          .get(Uri.parse("$baseUrl/auth/me"), headers: {"Authorization": token})
          .timeout(const Duration(seconds: 5));

      if (res.statusCode != 200) {
        await _storage.delete(key: _tokenKey);
        return AuthResultado(exito: false, mensaje: "Sesión expirada");
      }

      final usuario = UsuarioSesion.fromJson(jsonDecode(res.body));
      return AuthResultado(exito: true, token: token, usuario: usuario);
    } catch (e) {
      debugPrint("❌ AuthService.sesionGuardada error: $e");
      // Sin conexión: dejamos pasar con el token guardado, pero marcado.
      return AuthResultado(exito: false, mensaje: "Sin conexión para validar la sesión");
    }
  }
}

class AuthResultado {
  final bool exito;
  final String? mensaje;
  final String? token;
  final UsuarioSesion? usuario;

  AuthResultado({required this.exito, this.mensaje, this.token, this.usuario});
}