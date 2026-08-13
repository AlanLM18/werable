import 'package:flutter/material.dart';
import '../models/wearable_reading.dart';

class BatteryScreen extends StatelessWidget {
  final WearableReading lectura;

  const BatteryScreen({super.key, required this.lectura});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.battery_charging_full, color: Colors.greenAccent, size: 28),
        const SizedBox(height: 6),
        Text(
          "${lectura.bateria}%",
          style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        const Text(
          "Batería del dispositivo",
          style: TextStyle(color: Colors.white54, fontSize: 12),
        ),
      ],
    );
  }
}
