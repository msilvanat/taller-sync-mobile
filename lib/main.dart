import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'providers/auth_provider.dart';
import 'router/app_router.dart';
import 'services/api_client.dart';
import 'services/auth_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  final apiClient = ApiClient();
  final authService = AuthService(apiClient);
  final authProvider = AuthProvider(authService);

  runApp(TallerSyncApp(authProvider: authProvider));
}

class TallerSyncApp extends StatefulWidget {
  const TallerSyncApp({super.key, required this.authProvider});

  final AuthProvider authProvider;

  @override
  State<TallerSyncApp> createState() => _TallerSyncAppState();
}

class _TallerSyncAppState extends State<TallerSyncApp> {
  GoRouter? _router;

  @override
  void initState() {
    super.initState();
    widget.authProvider.init();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: widget.authProvider,
      child: Builder(
        builder: (context) {
          _router ??= AppRouter.create(context);
          return MaterialApp.router(
            title: 'TallerSync',
            debugShowCheckedModeBanner: false,
            theme: ThemeData(
              colorScheme: ColorScheme.fromSeed(seedColor: Colors.blueGrey),
              useMaterial3: true,
            ),
            routerConfig: _router!,
          );
        },
      ),
    );
  }
}
