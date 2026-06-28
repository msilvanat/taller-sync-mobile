import 'package:flutter/material.dart';

import '../../services/api_client.dart';
import '../../services/reparacion_service.dart';

class ClientesScreen extends StatefulWidget {
  const ClientesScreen({super.key});

  @override
  State<ClientesScreen> createState() => _ClientesScreenState();
}

class _ClientesScreenState extends State<ClientesScreen> {
  late final ReparacionService _service = ReparacionService(ApiClient());

  List<Map<String, dynamic>> _clientes = [];
  bool _cargando = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    try {
      final data = await _service.getClientes();
      setState(() {
        _clientes = data;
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

    return RefreshIndicator(
      onRefresh: _cargar,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _clientes.length,
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          final c = _clientes[index];
          final nombre =
              '${c['Nombre'] ?? ''} ${c['Apellido'] ?? ''}'.trim();

          return Card(
            child: ListTile(
              leading: const Icon(Icons.person),
              title: Text(nombre.isEmpty ? '—' : nombre),
              subtitle: Text('DNI: ${c['Dni'] ?? '—'} · Tel: ${c['Telefono'] ?? '—'}'),
            ),
          );
        },
      ),
    );
  }
}
