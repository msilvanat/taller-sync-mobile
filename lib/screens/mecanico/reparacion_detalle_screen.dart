import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../models/reparacion.dart';
import '../../providers/auth_provider.dart';
import '../../services/api_client.dart';
import '../../services/reparacion_service.dart';

class ReparacionDetalleScreen extends StatefulWidget {
  const ReparacionDetalleScreen({super.key, required this.id});

  final int id;

  @override
  State<ReparacionDetalleScreen> createState() =>
      _ReparacionDetalleScreenState();
}

class _ReparacionDetalleScreenState extends State<ReparacionDetalleScreen> {
  late final ReparacionService _service = ReparacionService(ApiClient());

  Map<String, dynamic>? _reparacion;
  List<HistorialEstadoItem> _historial = [];
  List<EstadoItem> _estados = [];
  int? _estadoSeleccionado;
  bool _cargando = true;
  bool _guardando = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    setState(() {
      _cargando = true;
      _error = null;
    });

    try {
      final results = await Future.wait([
        _service.getReparacion(widget.id),
        _service.getHistorial(widget.id),
        _service.getEstados(),
      ]);

      final rep = results[0] as Map<String, dynamic>;
      final historial = results[1] as List<HistorialEstadoItem>;
      final estados = results[2] as List<EstadoItem>;

      setState(() {
        _reparacion = rep;
        _historial = historial;
        _estados = estados;
        _estadoSeleccionado = rep['Estado'] as int?;
      });
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      setState(() => _cargando = false);
    }
  }

  Future<void> _guardarEstado() async {
    if (_reparacion == null || _estadoSeleccionado == null) return;

    final usuario = context.read<AuthProvider>().usuario;
    if (usuario == null) return;

    setState(() => _guardando = true);

    try {
      await _service.actualizarEstado(
        reparacionActual: _reparacion!,
        nuevoEstadoId: _estadoSeleccionado!,
        idUsuarioModificacion: usuario.id,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Estado actualizado')),
        );
        await _cargar();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final formato = DateFormat('dd/MM/yyyy HH:mm');

    return Scaffold(
      appBar: AppBar(
        title: Text('Reparación #${widget.id}'),
      ),
      body: _cargando
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text(_error!))
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _reparacion!['Descripcion']?.toString() ??
                                  'Sin descripción',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 8),
                            Text('Vehículo ID: ${_reparacion!['idVehiculo']}'),
                            Text('Costo: \$${_reparacion!['Total'] ?? '—'}'),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Cambiar estado',
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<int>(
                      value: _estadoSeleccionado,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                      ),
                      items: _estados
                          .map(
                            (e) => DropdownMenuItem(
                              value: e.id,
                              child: Text(e.nombre),
                            ),
                          )
                          .toList(),
                      onChanged: _guardando
                          ? null
                          : (v) => setState(() => _estadoSeleccionado = v),
                    ),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: _guardando ? null : _guardarEstado,
                      child: _guardando
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Guardar estado'),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Historial de estados',
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    const SizedBox(height: 8),
                    if (_historial.isEmpty)
                      const Text('Sin registros.')
                    else
                      ..._historial.map(
                        (item) => ListTile(
                          leading: const Icon(Icons.timeline),
                          title: Text(item.estadoNombre),
                          subtitle: Text(
                            item.fechaHora != null
                                ? formato.format(item.fechaHora!)
                                : '—',
                          ),
                        ),
                      ),
                  ],
                ),
    );
  }
}
