import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../models/reparacion.dart';
import '../../services/api_client.dart';
import '../../services/cliente_service.dart';
import 'historial_screen.dart';

class MisReparacionesScreen extends StatefulWidget {
  const MisReparacionesScreen({super.key});

  @override
  State<MisReparacionesScreen> createState() => _MisReparacionesScreenState();
}

class _MisReparacionesScreenState extends State<MisReparacionesScreen> {
  late final ClienteService _service = ClienteService(ApiClient());

  List<Reparacion> _reparaciones = [];
  bool _cargando = true;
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
      final data = await _service.getMisReparaciones();
      setState(() => _reparaciones = data);
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      setState(() => _cargando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_cargando) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_error!, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            FilledButton(onPressed: _cargar, child: const Text('Reintentar')),
          ],
        ),
      );
    }

    if (_reparaciones.isEmpty) {
      return const Center(
        child: Text('No tenés reparaciones registradas.'),
      );
    }

    final formato = DateFormat('dd/MM/yyyy');

    return RefreshIndicator(
      onRefresh: _cargar,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _reparaciones.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final rep = _reparaciones[index];
          return Card(
            child: ListTile(
              title: Text(rep.vehiculoLabel),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 4),
                  Text(rep.descripcion ?? 'Sin descripción'),
                  const SizedBox(height: 4),
                  Text('Estado: ${rep.estadoNombre ?? '—'}'),
                  if (rep.fechaAlta != null)
                    Text('Alta: ${formato.format(rep.fechaAlta!)}'),
                ],
              ),
              isThreeLine: true,
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => ClienteHistorialScreen(
                      idReparacion: rep.id,
                      titulo: rep.vehiculoLabel,
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
