import 'package:flutter/foundation.dart';

import '../models/usuario.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider(this._authService);

  final AuthService _authService;

  Usuario? _usuario;
  bool _cargando = true;

  Usuario? get usuario => _usuario;
  bool get cargando => _cargando;
  bool get autenticado => _usuario != null;

  Future<void> init() async {
    _usuario = await _authService.restoreSession();
    _cargando = false;
    notifyListeners();
  }

  Future<void> login(
    String email,
    String password,
    TipoAcceso tipoAcceso,
  ) async {
    _usuario = await _authService.login(email, password, tipoAcceso);
    notifyListeners();
  }

  Future<void> logout() async {
    await _authService.logout();
    _usuario = null;
    notifyListeners();
  }
}
