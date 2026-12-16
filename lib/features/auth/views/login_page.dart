import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
//core
import 'package:flutter_application_1/core/state/user_state.dart';
//data
import 'package:flutter_application_1/data/models/login_dto.dart';
//widgets
import 'package:flutter_application_1/features/dashboard.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  bool _isSubmitting = false;

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  //metodo per postare a api/auth/login
  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    //assegnazione a oggetto da campi del form
    final creds = LoginDto(
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );

    try {
      //chiamata post e risposta
      final response = await context.read<UserState>().login(creds);

      if (!mounted) return; //uscita in caso di non so ancora cosa
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const DashboardPage()),
      );

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(response.message)));
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Errore durante il login: $e')));
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  //dispose valori del form all'unmount della pagina
  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  //creazione della schermata da montare
  @override
  Widget build(BuildContext context) {
    final bool isLoading = context.watch<UserState>().isLoading;
    //Scaffold = "window"
    return Scaffold(
      //AppBar = elemento material per header di "pagina"
      appBar: AppBar(title: const Text('Login'), centerTitle: true),
      body: Padding(
        //
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Inserisci la tua email';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 20),

              TextFormField(
                controller: _passwordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Password',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Inserisci la password';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 20),

              ElevatedButton(
                onPressed: (isLoading || _isSubmitting) ? null : _login,
                child: (isLoading || _isSubmitting)
                    ? const CircularProgressIndicator()
                    : const Text('Accedi'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
