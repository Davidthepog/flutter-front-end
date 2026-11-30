import 'package:material_ui/material_ui.dart';
import 'package:flutter_application_1/core/state/user_state.dart';
import 'package:flutter_application_1/features/auth/views/login_page.dart';
import 'package:provider/provider.dart';

class LogoutButton extends StatelessWidget {
  // final VoidCallback onPressed;

  const LogoutButton({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: "Logout",
      onPressed: () async {
        try {
          await context.read<UserState>().logOut();

          if (!context.mounted) return;

          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (context) => const LoginPage()),
            (route) => false,
          );

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Logout effettuato con successo")),
          );
        } catch (e) {
          if (!context.mounted) return;

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Errore durante il logout: $e')),
          );
        }
      },
      icon: const Icon(Icons.power_settings_new),
    );
  }
}
