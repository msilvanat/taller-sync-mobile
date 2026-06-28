import 'package:flutter/material.dart';

import '../../services/api_client.dart';
import '../../services/reparacion_service.dart';

class VehiculosScreen extends StatefulWidget {
  const VehiculosScreen({super.key});

  @override
  State<VehiculosScreen> createState() => _VehiculosScreenState();
}

class _VehiculosScreenState extends State<VehiculosScreen> {
  late final ReparacionService _service = ReparacionService(ApiClient());

  List<Map<String, dynamic>> _vehiculos = [];
  bool _cargando = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    try {
      final data = await _service.getVehiculos();
      setState(() {
        _vehiculos = data;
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
        itemCount: _vehiculos.length,
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          final v = _vehiculos[index];
          final dominio = v['Dominio']?.toString() ?? '—';
          final marca = v['Marca']?.toString() ?? '';
          final modelo = v['Modelo']?.toString() ?? '';

          return Card(
            child: ListTile(
              leading: const Icon(Icons.directions_car),
              title: Text(dominio),
              subtitle: Text('$marca $modelo'.trim()),
            ),
          );
        },
      ),
    );
  }
}
