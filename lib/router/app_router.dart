import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../screens/auth/login_screen.dart';
import '../screens/cliente/mi_perfil_screen.dart';
import '../screens/cliente/mis_reparaciones_screen.dart';
import '../screens/mecanico/clientes_screen.dart';
import '../screens/mecanico/historial_global_screen.dart';
import '../screens/mecanico/reparacion_detalle_screen.dart';
import '../screens/mecanico/reparaciones_screen.dart';
import '../screens/mecanico/vehiculos_screen.dart';

class AppRouter {
  static GoRouter create(BuildContext context) {
    final auth = context.read<AuthProvider>();

    return GoRouter(
      initialLocation: '/login',
      refreshListenable: auth,
      redirect: (context, state) {
        final loggedIn = auth.autenticado;
        final enLogin = state.matchedLocation == '/login';

        if (auth.cargando) return null;

        if (!loggedIn && !enLogin) return '/login';
        if (loggedIn && enLogin) {
          final rol = auth.usuario!.rol;
          if (rol == 'Cliente') return '/cliente/reparaciones';
          return '/mecanico/reparaciones';
        }

        return null;
      },
      routes: [
        GoRoute(
          path: '/login',
          builder: (context, state) => const LoginScreen(),
        ),
        ShellRoute(
          builder: (context, state, child) =>
              ClienteShell(child: child),
          routes: [
            GoRoute(
              path: '/cliente/reparaciones',
              builder: (context, state) => const MisReparacionesScreen(),
            ),
            GoRoute(
              path: '/cliente/perfil',
              builder: (context, state) => const MiPerfilScreen(),
            ),
          ],
        ),
        ShellRoute(
          builder: (context, state, child) =>
              MecanicoShell(child: child),
          routes: [
            GoRoute(
              path: '/mecanico/reparaciones',
              builder: (context, state) => const ReparacionesScreen(),
            ),
            GoRoute(
              path: '/mecanico/reparaciones/:id',
              builder: (context, state) => ReparacionDetalleScreen(
                id: int.parse(state.pathParameters['id']!),
              ),
            ),
            GoRoute(
              path: '/mecanico/vehiculos',
              builder: (context, state) => const VehiculosScreen(),
            ),
            GoRoute(
              path: '/mecanico/clientes',
              builder: (context, state) => const ClientesScreen(),
            ),
            GoRoute(
              path: '/mecanico/historial',
              builder: (context, state) => const HistorialGlobalScreen(),
            ),
          ],
        ),
      ],
    );
  }
}

class ClienteShell extends StatelessWidget {
  const ClienteShell({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('TallerSync — Cliente'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => context.read<AuthProvider>().logout(),
          ),
        ],
      ),
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex(context),
        onDestinationSelected: (index) {
          switch (index) {
            case 0:
              context.go('/cliente/reparaciones');
            case 1:
              context.go('/cliente/perfil');
          }
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.build_circle_outlined),
            label: 'Reparaciones',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            label: 'Mi perfil',
          ),
        ],
      ),
    );
  }

  int _selectedIndex(BuildContext context) {
    final path = GoRouterState.of(context).uri.path;
    if (path.startsWith('/cliente/perfil')) return 1;
    return 0;
  }
}

class MecanicoShell extends StatelessWidget {
  const MecanicoShell({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final path = GoRouterState.of(context).uri.path;
    final enDetalle = path.contains('/mecanico/reparaciones/');

    if (enDetalle) {
      return Scaffold(body: child);
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('TallerSync — Taller'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => context.read<AuthProvider>().logout(),
          ),
        ],
      ),
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex(context),
        onDestinationSelected: (index) {
          switch (index) {
            case 0:
              context.go('/mecanico/reparaciones');
            case 1:
              context.go('/mecanico/vehiculos');
            case 2:
              context.go('/mecanico/clientes');
            case 3:
              context.go('/mecanico/historial');
          }
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.build_outlined),
            label: 'Reparaciones',
          ),
          NavigationDestination(
            icon: Icon(Icons.directions_car_outlined),
            label: 'Vehículos',
          ),
          NavigationDestination(
            icon: Icon(Icons.people_outline),
            label: 'Clientes',
          ),
          NavigationDestination(
            icon: Icon(Icons.history),
            label: 'Historial',
          ),
        ],
      ),
    );
  }

  int _selectedIndex(BuildContext context) {
    final path = GoRouterState.of(context).uri.path;
    if (path.startsWith('/mecanico/vehiculos')) return 1;
    if (path.startsWith('/mecanico/clientes')) return 2;
    if (path.startsWith('/mecanico/historial')) return 3;
    return 0;
  }
}
