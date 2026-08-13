/// Representa una lectura biométrica del wearable en un momento dado.
/// Se genera localmente (simulando el sensor) y se envía al backend real.
class WearableReading {
  final int frecuenciaCardiaca;
  final double temperatura;
  final int spo2;
  final int pasos;
  final int calorias;
  final String actividad;
  final int bateria;

  const WearableReading({
    required this.frecuenciaCardiaca,
    required this.temperatura,
    required this.spo2,
    required this.pasos,
    required this.calorias,
    required this.actividad,
    required this.bateria,
  });

  Map<String, dynamic> toJson() => {
        "frecuenciaCardiaca": frecuenciaCardiaca,
        "temperatura": temperatura,
        "spo2": spo2,
        "pasos": pasos,
        "calorias": calorias,
        "actividad": actividad,
        "bateria": bateria,
      };
}
