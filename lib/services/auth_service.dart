import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../models/usuario.dart';
import 'api_client.dart';

enum TipoAcceso { cliente, taller }

class AuthService {
  AuthService(this._api);

  final ApiClient _api;
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  Future<Usuario> login(
    String email,
    String password,
    TipoAcceso tipoAcceso,
  ) async {
    final response = await _api.dio.post(
      '/api/Usuario/login',
      data: {'Email': email, 'password': password},
    );

    final data = response.data as Map<String, dynamic>;
    final usuario = Usuario.fromJson(data);

    if (tipoAcceso == TipoAcceso.cliente && !usuario.esCliente) {
      throw AuthException('Esta cuenta no es de cliente.');
    }

    if (tipoAcceso == TipoAcceso.taller && !usuario.esRolTaller) {
      throw AuthException('Esta cuenta no pertenece al taller.');
    }

    final token = data['token'] as String;
    await _api.saveToken(token);
    await _storage.write(key: 'usuario', value: _encodeUsuario(usuario));

    return usuario;
  }

  Future<Usuario?> restoreSession() async {
    final token = await _api.getToken();
    final raw = await _storage.read(key: 'usuario');
    if (token == null || raw == null) return null;

    final parts = raw.split('|');
    if (parts.length < 3) return null;

    return Usuario(
      id: int.tryParse(parts[0]) ?? 0,
      email: parts[1],
      rol: parts[2],
    );
  }

  Future<void> logout() async {
    await _api.clearToken();
    await _storage.delete(key: 'usuario');
  }

  String _encodeUsuario(Usuario usuario) =>
      '${usuario.id}|${usuario.email}|${usuario.rol}';
}

class AuthException implements Exception {
  AuthException(this.message);
  final String message;

  @override
  String toString() => message;
}

String mensajeErrorDio(Object error) {
  if (error is AuthException) return error.message;
  if (error is DioException) {
    if (error.response?.statusCode == 401) {
      return 'Email o contraseña incorrectos.';
    }
    if (error.response?.statusCode == 400) {
      return 'No se pudo conectar con la API. Verificá que use localhost (no 127.0.0.1).';
    }
    return error.message ?? 'Error de conexión con la API.';
  }
  return error.toString();
}
