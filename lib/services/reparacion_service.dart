import '../models/reparacion.dart';
import 'api_client.dart';

class ReparacionService {
  ReparacionService(this._api);

  final ApiClient _api;

  Future<List<Reparacion>> getReparaciones() async {
    final response = await _api.dio.get('/api/Reparacion');
    final list = response.data as List<dynamic>;
    return list
        .map((e) => Reparacion.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Map<String, dynamic>> getReparacion(int id) async {
    final response = await _api.dio.get('/api/Reparacion/$id');
    return response.data as Map<String, dynamic>;
  }

  Future<List<HistorialEstadoItem>> getHistorial(int idReparacion) async {
    final response = await _api.dio.get(
      '/api/HistorialEstado/reparacion/$idReparacion',
    );
    final list = response.data as List<dynamic>;
    return list
        .map((e) => HistorialEstadoItem.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<HistorialEstadoItem>> getHistorialGlobal() async {
    final response = await _api.dio.get('/api/HistorialEstado/detalle');
    final list = response.data as List<dynamic>;
    return list
        .map((e) => HistorialEstadoItem.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<EstadoItem>> getEstados() async {
    final response = await _api.dio.get('/api/Estado');
    final list = response.data as List<dynamic>;
    return list
        .map((e) => EstadoItem.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> actualizarEstado({
    required Map<String, dynamic> reparacionActual,
    required int nuevoEstadoId,
    required int idUsuarioModificacion,
  }) async {
    final id = reparacionActual['id'] as int;
    final costo = (reparacionActual['Servicio'] as num?)?.toDouble() ?? 0;

    await _api.dio.put(
      '/api/Reparacion/$id',
      data: {
        'Descripcion': reparacionActual['Descripcion'],
        'Servicio': costo,
        'CostoRespuesto': reparacionActual['CostoRespuesto'] ?? 0,
        'Total': reparacionActual['Total'] ?? costo,
        'Estado': nuevoEstadoId,
        'idTipoTrabajo': reparacionActual['idTipoTrabajo'],
        'idVehiculo': reparacionActual['idVehiculo'],
        'idUsuario': reparacionActual['idUsuario'],
        'idUsuarioModificacion': idUsuarioModificacion,
        'FechaModificacion': DateTime.now().toIso8601String(),
      },
    );
  }

  Future<List<Map<String, dynamic>>> getVehiculos() async {
    final response = await _api.dio.get('/api/Vehiculo');
    return (response.data as List<dynamic>)
        .map((e) => e as Map<String, dynamic>)
        .toList();
  }

  Future<List<Map<String, dynamic>>> getClientes() async {
    final response = await _api.dio.get('/api/Cliente');
    return (response.data as List<dynamic>)
        .map((e) => e as Map<String, dynamic>)
        .toList();
  }
}
