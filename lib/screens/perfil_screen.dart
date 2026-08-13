import 'package:flutter/material.dart';
import '../models/usuario_sesion.dart';

/// Última pantalla del carrusel: identifica quién tiene la sesión activa
/// y permite cerrarla explícitamente.
class PerfilScreen extends StatefulWidget {
  final UsuarioSesion usuario;
  final Future<void> Function() onLogout;

  const PerfilScreen({super.key, required this.usuario, required this.onLogout});

  @override
  State<PerfilScreen> createState() => _PerfilScreenState();
}

class _PerfilScreenState extends State<PerfilScreen> {
  bool _cerrando = false;

  Future<void> _confirmarLogout() async {
    setState(() => _cerrando = true);
    await widget.onLogout();
    // No hace falta setState después: el widget padre reemplaza toda la
    // pantalla por LoginScreen en cuanto onLogout termina.
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.account_circle, color: Colors.white70, size: 28),
        const SizedBox(height: 6),
        Text(widget.usuario.nombre, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        GestureDetector(
          onTap: _cerrando ? null : _confirmarLogout,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.redAccent.withOpacity(0.15),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.redAccent),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.logout, color: Colors.redAccent, size: 14),
                const SizedBox(width: 6),
                Text(
                  _cerrando ? "Cerrando..." : "Cerrar sesión",
                  style: const TextStyle(color: Colors.redAccent, fontSize: 11),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}