class Usuario {
  final int id;
  final String email;
  final String rol;

  const Usuario({
    required this.id,
    required this.email,
    required this.rol,
  });

  bool get esCliente => rol == 'Cliente';
  bool get esMecanico => rol == 'Mecanico';
  bool get esAdministrador => rol == 'Administrador';
  bool get esRolTaller => esMecanico || esAdministrador;

  factory Usuario.fromJson(Map<String, dynamic> json) {
    return Usuario(
      id: json['id'] as int,
      email: json['email'] as String? ?? '',
      rol: json['rol'] as String? ?? 'Mecanico',
    );
  }
}
