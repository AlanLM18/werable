import 'package:flutter/material.dart';
import 'models/usuario_sesion.dart';
import 'services/auth_service.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';

void main() => runApp(const SafeMotionWatchApp());

class SafeMotionWatchApp extends StatelessWidget {
  const SafeMotionWatchApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: AppScaffold(),
    );
  }
}

class AppScaffold extends StatefulWidget {
  const AppScaffold({super.key});

  @override
  State<AppScaffold> createState() => _AppScaffoldState();
}

class _AppScaffoldState extends State<AppScaffold> {
  bool _cargando = true;
  String? _token;
  UsuarioSesion? _usuario;

  @override
  void initState() {
    super.initState();
    _verificarSesionExistente();
  }

  Future<void> _verificarSesionExistente() async {
    final resultado = await AuthService.sesionGuardada();

    if (!mounted) return;

    setState(() {
      if (resultado.exito) {
        _token = resultado.token;
        _usuario = resultado.usuario;
      }
      _cargando = false;
    });
  }

  void _onLoginExitoso(String token, UsuarioSesion usuario) {
    setState(() {
      _token = token;
      _usuario = usuario;
    });
  }

  Future<void> _onLogout() async {
    await AuthService.logout();

    if (!mounted) return;

    setState(() {
      _token = null;
      _usuario = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_cargando) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: CircularProgressIndicator(
            color: Colors.tealAccent,
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: (_token == null || _usuario == null)
          ? LoginScreen(onLoginExitoso: _onLoginExitoso)
          : HomeScreen(
              token: _token!,
              usuario: _usuario!,
              onLogout: _onLogout,
            ),
    );
  }
}