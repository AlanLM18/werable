import 'dart:async';
import 'package:flutter/material.dart';
import '../models/wearable_reading.dart';
import '../models/usuario_sesion.dart';
import '../services/api_service.dart';
import '../services/sensor_simulator.dart';
import '../widgets/round_background.dart';
import 'heart_rate_screen.dart';
import 'battery_screen.dart';
import 'status_screen.dart';
import 'perfil_screen.dart';

const _intervaloEnvio = Duration(seconds: 5);

/// Pantalla principal PROTEGIDA del wearable (solo se llega aquí tras un
/// login exitoso). Cada [_intervaloEnvio] genera una lectura (simulando el
/// sensor) y la envía al backend real, autenticada con el token de sesión.
class HomeScreen extends StatefulWidget {
  final String token;
  final UsuarioSesion usuario;
  final Future<void> Function() onLogout;

  const HomeScreen({
    super.key,
    required this.token,
    required this.usuario,
    required this.onLogout,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final SensorSimulator _simulator = SensorSimulator();
  Timer? _timer;

  WearableReading? _ultimaLectura;
  bool _sincronizado = false;
  bool _enviando = false;

  @override
  void initState() {
    super.initState();
    _tick(); // primera lectura inmediata
    _timer = Timer.periodic(_intervaloEnvio, (_) => _tick());
  }

  Future<void> _tick() async {
    final lectura = _simulator.generar();
    setState(() {
      _ultimaLectura = lectura;
      _enviando = true;
    });

    final ok = await ApiService.enviarMedicion(lectura, widget.token);

    if (!mounted) return;
    setState(() {
      _sincronizado = ok;
      _enviando = false;
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lectura = _ultimaLectura;

    return RoundBackground(
      child: lectura == null
          ? const CircularProgressIndicator(color: Colors.tealAccent)
          : PageView(
              children: [
                _SummaryPage(
                  lectura: lectura,
                  usuario: widget.usuario,
                  sincronizado: _sincronizado,
                  enviando: _enviando,
                ),
                HeartRateScreen(lectura: lectura),
                BatteryScreen(lectura: lectura),
                StatusScreen(sincronizado: _sincronizado, enviando: _enviando),
                PerfilScreen(usuario: widget.usuario, onLogout: widget.onLogout),
              ],
            ),
    );
  }
}

class _SummaryPage extends StatelessWidget {
  final WearableReading lectura;
  final UsuarioSesion usuario;
  final bool sincronizado;
  final bool enviando;

  const _SummaryPage({
    required this.lectura,
    required this.usuario,
    required this.sincronizado,
    required this.enviando,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(usuario.nombre, style: const TextStyle(color: Colors.white70, fontSize: 10)),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                enviando ? Icons.sync : (sincronizado ? Icons.cloud_done : Icons.cloud_off),
                size: 12,
                color: enviando ? Colors.amber : (sincronizado ? Colors.tealAccent : Colors.redAccent),
              ),
              const SizedBox(width: 4),
              Text(
                enviando ? "Enviando..." : (sincronizado ? "Sincronizado" : "Sin conexión"),
                style: const TextStyle(color: Colors.white54, fontSize: 10),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _StatMini(label: "BPM", value: "${lectura.frecuenciaCardiaca}", color: Colors.redAccent),
              _StatMini(label: "°C", value: "${lectura.temperatura}", color: Colors.white),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _StatMini(label: "Pasos", value: "${lectura.pasos}", color: Colors.tealAccent),
              _StatMini(label: "Bat.", value: "${lectura.bateria}%", color: Colors.greenAccent),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatMini extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _StatMini({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label, style: const TextStyle(color: Colors.white54, fontSize: 11)),
        Text(value, style: TextStyle(color: color, fontSize: 20, fontWeight: FontWeight.bold)),
      ],
    );
  }
}
