import 'package:flutter/material.dart';
import '../models/wearable_reading.dart';

class HeartRateScreen extends StatelessWidget {
  final WearableReading lectura;

  const HeartRateScreen({super.key, required this.lectura});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.favorite, color: Colors.redAccent, size: 28),
        const SizedBox(height: 6),
        Text(
          "${lectura.frecuenciaCardiaca} BPM",
          style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(
          lectura.actividad,
          style: const TextStyle(color: Colors.white54, fontSize: 12),
        ),
      ],
    );
  }
}
