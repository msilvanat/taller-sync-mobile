import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../services/api_client.dart';
import '../../services/cliente_service.dart';

class MiPerfilScreen extends StatefulWidget {
  const MiPerfilScreen({super.key});

  @override
  State<MiPerfilScreen> createState() => _MiPerfilScreenState();
}

class _MiPerfilScreenState extends State<MiPerfilScreen> {
  late final ClienteService _service = ClienteService(ApiClient());

  Map<String, dynamic>? _perfil;
  bool _cargando = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    try {
      final data = await _service.getMiPerfil();
      setState(() {
        _perfil = data;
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

    final perfil = _perfil!;
    final formato = DateFormat('dd/MM/yyyy');

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _FilaPerfil(
          label: 'Nombre',
          value: '${perfil['Nombre'] ?? ''} ${perfil['Apellido'] ?? ''}'.trim(),
        ),
        _FilaPerfil(label: 'Email', value: perfil['Email']?.toString() ?? '—'),
        _FilaPerfil(label: 'DNI', value: perfil['Dni']?.toString() ?? '—'),
        _FilaPerfil(
          label: 'Teléfono',
          value: perfil['Telefono']?.toString() ?? '—',
        ),
        _FilaPerfil(
          label: 'Fecha de registro',
          value: perfil['Fecha'] != null
              ? formato.format(DateTime.parse(perfil['Fecha'].toString()))
              : '—',
        ),
      ],
    );
  }
}

class _FilaPerfil extends StatelessWidget {
  const _FilaPerfil({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        title: Text(label, style: Theme.of(context).textTheme.labelLarge),
        subtitle: Text(value),
      ),
    );
  }
}
