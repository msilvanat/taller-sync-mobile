import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../models/reparacion.dart';
import '../../services/api_client.dart';
import '../../services/reparacion_service.dart';

class HistorialGlobalScreen extends StatefulWidget {
  const HistorialGlobalScreen({super.key});

  @override
  State<HistorialGlobalScreen> createState() => _HistorialGlobalScreenState();
}

class _HistorialGlobalScreenState extends State<HistorialGlobalScreen> {
  late final ReparacionService _service = ReparacionService(ApiClient());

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
      final data = await _service.getHistorialGlobal();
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
    if (_cargando) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(child: Text(_error!));
    }

    final formato = DateFormat('dd/MM/yyyy HH:mm');

    return RefreshIndicator(
      onRefresh: _cargar,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _historial.length,
        separatorBuilder: (_, __) => const Divider(),
        itemBuilder: (context, index) {
          final item = _historial[index];
          return ListTile(
            leading: const Icon(Icons.history),
            title: Text('Rep. #${item.idReparacion} — ${item.estadoNombre}'),
            subtitle: Text(
              [
                if (item.reparacionDescripcion != null)
                  item.reparacionDescripcion,
                if (item.fechaHora != null) formato.format(item.fechaHora!),
              ].whereType<String>().join('\n'),
            ),
            isThreeLine: true,
          );
        },
      ),
    );
  }
}
