class Reparacion {
  final int id;
  final String? descripcion;
  final String? estadoNombre;
  final int? estado;
  final String? tipoTrabajoNombre;
  final String? vehiculoDominio;
  final String? vehiculoMarca;
  final String? vehiculoModelo;
  final String? vehiculoColor;
  final double? total;
  final double? servicio;
  final DateTime? fechaAlta;
  final DateTime? fechaModificacion;
  final String? emailMecanico;

  const Reparacion({
    required this.id,
    this.descripcion,
    this.estadoNombre,
    this.estado,
    this.tipoTrabajoNombre,
    this.vehiculoDominio,
    this.vehiculoMarca,
    this.vehiculoModelo,
    this.vehiculoColor,
    this.total,
    this.servicio,
    this.fechaAlta,
    this.fechaModificacion,
    this.emailMecanico,
  });

  String get vehiculoLabel {
    final partes = [
      vehiculoDominio,
      vehiculoMarca,
      vehiculoModelo,
    ].where((p) => p != null && p.isNotEmpty).toList();
    return partes.isEmpty ? '—' : partes.join(' · ');
  }

  factory Reparacion.fromJson(Map<String, dynamic> json) {
    return Reparacion(
      id: json['id'] as int,
      descripcion: json['Descripcion'] as String?,
      estadoNombre: json['EstadoNombre'] as String?,
      estado: json['Estado'] as int?,
      tipoTrabajoNombre: json['TipoTrabajoNombre'] as String?,
      vehiculoDominio: json['VehiculoDominio'] as String?,
      vehiculoMarca: json['VehiculoMarca'] as String?,
      vehiculoModelo: json['VehiculoModelo'] as String?,
      vehiculoColor: json['VehiculoColor'] as String?,
      total: _toDouble(json['Total']),
      servicio: _toDouble(json['Servicio']),
      fechaAlta: _toDateTime(json['FechaAlta']),
      fechaModificacion: _toDateTime(json['FechaModificacion']),
      emailMecanico: json['EmailMecanico'] as String?,
    );
  }

  static double? _toDouble(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString());
  }

  static DateTime? _toDateTime(dynamic value) {
    if (value == null) return null;
    return DateTime.tryParse(value.toString());
  }
}

class HistorialEstadoItem {
  final int id;
  final int idReparacion;
  final int idEstado;
  final String estadoNombre;
  final DateTime? fechaHora;
  final String? reparacionDescripcion;

  const HistorialEstadoItem({
    required this.id,
    required this.idReparacion,
    required this.idEstado,
    required this.estadoNombre,
    this.fechaHora,
    this.reparacionDescripcion,
  });

  factory HistorialEstadoItem.fromJson(Map<String, dynamic> json) {
    return HistorialEstadoItem(
      id: json['id'] as int,
      idReparacion: json['idReparacion'] as int,
      idEstado: json['idEstado'] as int,
      estadoNombre: json['EstadoNombre'] as String? ?? '—',
      fechaHora: Reparacion._toDateTime(json['FechaHora']),
      reparacionDescripcion: json['ReparacionDescripcion'] as String?,
    );
  }
}

class EstadoItem {
  final int id;
  final String nombre;

  const EstadoItem({required this.id, required this.nombre});

  factory EstadoItem.fromJson(Map<String, dynamic> json) {
    return EstadoItem(
      id: json['id'] as int,
      nombre: json['Nombre'] as String? ?? '—',
    );
  }
}
