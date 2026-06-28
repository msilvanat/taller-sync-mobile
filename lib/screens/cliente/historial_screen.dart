import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../models/reparacion.dart';
import '../../services/api_client.dart';
import '../../services/cliente_service.dart';

class ClienteHistorialScreen extends StatefulWidget {
  const ClienteHistorialScreen({
    super.key,
    required this.idReparacion,
    required this.titulo,
  });

  final int idReparacion;
  final String titulo;

  @override
  State<ClienteHistorialScreen> createState() => _ClienteHistorialScreenState();
}

class _ClienteHistorialScreenState extends State<ClienteHistorialScreen> {
  late final ClienteService _service = ClienteService(ApiClient());

  List<HistorialEstadoItem> _historial = [];
  bool _cargando = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    try {
      final data = await _service.getHistorial(widget.idReparacion);
      setState(() {
        _historial = data;
        _cargando = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _cargando = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final formato = DateFormat('dd/MM/yyyy HH:mm');

    return Scaffold(
      appBar: AppBar(
        title: Text('Reparación #${widget.idReparacion}'),
      ),
      body: _cargando
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text(_error!))
              : _historial.isEmpty
                  ? const Center(
                      child: Text('Sin cambios de estado registrados.'),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: _historial.length,
                      separatorBuilder: (_, __) => const Divider(),
                      itemBuilder: (context, index) {
                        final item = _historial[index];
                        return ListTile(
                          leading: const Icon(Icons.timeline),
                          title: Text(item.estadoNombre),
                          subtitle: Text(
                            item.fechaHora != null
                                ? formato.format(item.fechaHora!)
                                : '—',
                          ),
                        );
                      },
                    ),
    );
  }
}
