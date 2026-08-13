import 'package:flutter/material.dart';

class StatusScreen extends StatelessWidget {
  final bool sincronizado;
  final bool enviando;

  const StatusScreen({super.key, required this.sincronizado, required this.enviando});

  @override
  Widget build(BuildContext context) {
    final texto = enviando ? "Enviando..." : (sincronizado ? "Conectado" : "Sin conexión");
    final color = enviando ? Colors.amber : (sincronizado ? Colors.tealAccent : Colors.redAccent);

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.watch, color: color, size: 28),
        const SizedBox(height: 6),
        Text(
          texto,
          style: TextStyle(color: color, fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        const Text(
          "SafeBand X1",
          style: TextStyle(color: Colors.white54, fontSize: 12),
        ),
      ],
    );
  }
}
