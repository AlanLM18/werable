import 'package:flutter/material.dart';

/// Fondo circular estilo reloj, para envolver cualquier pantalla del widget.
class RoundBackground extends StatelessWidget {
  final Widget child;

  const RoundBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [Color(0xFF1E222B), Color(0xFF0F1115)],
        ),
      ),
      child: Center(child: child),
    );
  }
}
