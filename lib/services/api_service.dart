import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/wearable_reading.dart';

/// Cliente HTTP hacia el backend real (Spring Boot).
///
/// 10.0.2.2 es la dirección especial que usa el emulador de Android
/// (incluido el emulador de Wear OS) para llegar a "localhost" de la
/// máquina donde corre el backend. Si pruebas en un reloj físico o en
/// otro dispositivo de la misma red, cambia esto por la IP real de tu
/// computadora, por ejemplo "http://192.168.1.50:8080/api".
class ApiService {
  static const String baseUrl = "http://10.0.2.2:8080/api";

  /// Envía una lectura simulada al backend, autenticada con el token de
  /// la sesión activa (así el backend sabe a qué usuario pertenece).
  static Future<bool> enviarMedicion(WearableReading reading, String token) async {
    try {
      final res = await http
          .post(
            Uri.parse("$baseUrl/mediciones"),
            headers: {
              "Content-Type": "application/json",
              "Authorization": token,
            },
            body: jsonEncode(reading.toJson()),
          )
          .timeout(const Duration(seconds: 5));
      return res.statusCode == 200;
    } catch (_) {
      return false;
    }
  }
}
