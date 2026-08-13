import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../models/usuario_sesion.dart';

/// Pantalla de inicio de sesión del reloj: teclado numérico compacto para
/// capturar un PIN de 4 dígitos. Nunca guarda el PIN, solo lo manda una vez
/// al backend para autenticarse.
class LoginScreen extends StatefulWidget {
  final void Function(String token, UsuarioSesion usuario) onLoginExitoso;

  const LoginScreen({super.key, required this.onLoginExitoso});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  String _pin = "";
  bool _verificando = false;
  String? _error;

  void _agregarDigito(String d) {
    if (_pin.length >= 4 || _verificando) return;
    setState(() {
      _pin += d;
      _error = null;
    });
    if (_pin.length == 4) _intentarLogin();
  }

  void _borrar() {
    if (_pin.isEmpty || _verificando) return;
    setState(() => _pin = _pin.substring(0, _pin.length - 1));
  }

  Future<void> _intentarLogin() async {
    setState(() => _verificando = true);

    final resultado = await AuthService.login(_pin);

    // Pase lo que pase (éxito, PIN malo, o sin conexión), siempre
    // terminamos con _verificando = false, así el teclado nunca se
    // queda bloqueado esperando algo que no va a llegar.
    if (!mounted) return;

    if (resultado.exito) {
      widget.onLoginExitoso(resultado.token!, resultado.usuario!);
      return;
    }

    setState(() {
      _error = resultado.mensaje;
      _pin = "";
      _verificando = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black,
      // El SingleChildScrollView es la clave: si el contenido no cabe
      // (pantallas Wear OS chicas, o el mensaje de error es largo),
      // se desliza en vez de desbordarse y mostrar la franja amarilla.
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.lock, color: Colors.tealAccent, size: 16),
              const SizedBox(height: 2),
              Text(
                _verificando ? "Verificando..." : "Ingresa tu PIN",
                style: const TextStyle(color: Colors.white70, fontSize: 9),
              ),
              const SizedBox(height: 4),
              // Indicadores de los 4 dígitos (sin mostrar el número)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(4, (i) {
                  final lleno = i < _pin.length;
                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: lleno ? Colors.tealAccent : Colors.white24,
                    ),
                  );
                }),
              ),
              const SizedBox(height: 4),
              // Alto fijo para el error: así no empuja el teclado hacia
              // abajo cuando aparece/desaparece el mensaje.
              SizedBox(
                height: 18,
                child: _error != null
                    ? Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Text(
                          _error!,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: Colors.redAccent, fontSize: 8),
                        ),
                      )
                    : null,
              ),
              _TecladoNumerico(onDigito: _agregarDigito, onBorrar: _borrar),
            ],
          ),
        ),
      ),
    );
  }
}

class _TecladoNumerico extends StatelessWidget {
  final void Function(String) onDigito;
  final VoidCallback onBorrar;

  const _TecladoNumerico({required this.onDigito, required this.onBorrar});

  Widget _tecla(String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 24,
        height: 24,
        margin: const EdgeInsets.all(2),
        decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFF1E222B)),
        alignment: Alignment.center,
        child: Text(label, style: const TextStyle(color: Colors.white, fontSize: 11)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const filas = [
      ["1", "2", "3"],
      ["4", "5", "6"],
      ["7", "8", "9"],
      ["", "0", "<"],
    ];

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: filas.map((fila) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: fila.map((d) {
            if (d.isEmpty) return const SizedBox(width: 28, height: 28);
            if (d == "<") return _tecla("⌫", onBorrar);
            return _tecla(d, () => onDigito(d));
          }).toList(),
        );
      }).toList(),
    );
  }
}