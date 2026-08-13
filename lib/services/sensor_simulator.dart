import 'dart:math';
import '../models/wearable_reading.dart';

/// Simula lo que un sensor real del wearable leería. No hay hardware físico
/// disponible en el emulador, así que generamos valores realistas con
/// pequeñas variaciones respecto a una lectura anterior (random walk),
/// en vez de valores fijos.
class SensorSimulator {
  final Random _random = Random();

  int _frecuencia = 75;
  double _temperatura = 36.4;
  int _spo2 = 97;
  int _pasos = 0;
  int _calorias = 0;
  int _bateria = 100;

  static const List<String> _actividades = [
    "Reposo",
    "Caminando",
    "Ejercicio ligero",
  ];

  WearableReading generar() {
    _frecuencia += _random.nextInt(7) - 3; // -3 a +3
    _frecuencia = _frecuencia.clamp(58, 130);

    _temperatura += (_random.nextDouble() - 0.5) * 0.2;
    _temperatura = double.parse(_temperatura.clamp(35.8, 38.2).toStringAsFixed(1));

    _spo2 += _random.nextInt(3) - 1; // -1 a +1
    _spo2 = _spo2.clamp(90, 100);

    _pasos += _random.nextInt(15);
    _calorias = (_pasos * 0.04).round();

    if (_bateria > 0 && _random.nextInt(10) == 0) {
      _bateria -= 1;
    }

    final actividad = _actividades[_random.nextInt(_actividades.length)];

    return WearableReading(
      frecuenciaCardiaca: _frecuencia,
      temperatura: _temperatura,
      spo2: _spo2,
      pasos: _pasos,
      calorias: _calorias,
      actividad: actividad,
      bateria: _bateria,
    );
  }
}
