import '../models/reparacion.dart';
import 'api_client.dart';

class ClienteService {
  ClienteService(this._api);

  final ApiClient _api;

  Future<List<Reparacion>> getMisReparaciones() async {
    final response = await _api.dio.get('/api/Cliente/mis-reparaciones');
    final list = response.data as List<dynamic>;
    return list
        .map((e) => Reparacion.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<HistorialEstadoItem>> getHistorial(int idReparacion) async {
    final response = await _api.dio.get(
      '/api/Cliente/mis-reparaciones/$idReparacion/historial',
    );
    final list = response.data as List<dynamic>;
    return list
        .map((e) => HistorialEstadoItem.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Map<String, dynamic>> getMiPerfil() async {
    final response = await _api.dio.get('/api/Cliente/mi-perfil');
    return response.data as Map<String, dynamic>;
  }
}
