// import 'package:flutter/material.dart';
import 'package:flutter_application_1/data/services/api_handler.dart';
import 'package:flutter_application_1/data/services/auth_service.dart';
import 'package:material_ui/material_ui.dart';

// import 'package:flutter_application_1/main_page.dart';
import 'package:flutter_application_1/features/auth/views/login_page.dart';
import 'package:flutter_application_1/features/dashboard.dart';
import 'package:flutter_application_1/data/repositories/user_repository.dart';
import 'package:flutter_application_1/core/state/user_state.dart';

import 'package:provider/provider.dart';

//import 'package:http/http.dart' as https;

//var url=Uri.http('https://localhost:7052/api/utenze');

void main() {
  // runApp(const MainApp());

  runApp(
    MultiProvider(
      providers: [
        Provider(create: (_) => UserRepository()),
        Provider(create: (_) => AuthService()),
        Provider(create: (context) => ApiHandler(context.read<AuthService>())),
        ChangeNotifierProvider(
          create: (context) => UserState(
            context.read<UserRepository>(),
            context.read<AuthService>(),
            context.read<ApiHandler>(),
          ),
        ),
      ],
      child: const MainApp(),
    ),
  );
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});
  @override
  Widget build(BuildContext context) {
    // return const MaterialApp(home: MainPage());
    // return const MaterialApp(home: LoginPage());
    // return const MaterialApp(home: DashboardPage());
    return const MaterialApp(home: AuthGate());
  }
}

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  late Future<bool> _authCheck;

  @override
  void initState() {
    super.initState();

    _authCheck = context.read<UserState>().initialize();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: _authCheck,
      builder: (context, snapshot) {
        // Controllo ancora in corso
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        //check per errori in snapshot
        if (snapshot.hasError) {
          return Scaffold(
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Server non raggiungibile'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        _authCheck = context.read<UserState>().initialize();
                      });
                    },
                    child: const Text('Riprova'),
                  ),
                ],
              ),
            ),
          );
        }
        // Token presente
        if (snapshot.data == true) {
          return const DashboardPage();
        }

        // Token assente
        return const LoginPage();
      },
    );
  }
}
