/// Datos mínimos del usuario autenticado en el reloj (no incluye el PIN).
///
/// Ya no tiene "rol" — desde que quitamos el panel de administración,
/// todos los usuarios son equivalentes (cada quien ve solo lo suyo).
class UsuarioSesion {
  final int id;
  final String nombre;

  const UsuarioSesion({required this.id, required this.nombre});

  factory UsuarioSesion.fromJson(Map<String, dynamic> json) => UsuarioSesion(
        id: json["id"],
        nombre: json["nombre"],
      );
}