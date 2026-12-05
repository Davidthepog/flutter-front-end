import 'package:flutter_application_1/features/nuova_segnalazione.dart';
import 'package:material_ui/material_ui.dart';

class CreaSegnalazioneButton extends StatelessWidget {
  const CreaSegnalazioneButton({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: "Crea nuova segnalazione",
      onPressed: () {
        if (!context.mounted) return;
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const NuovaSegnalazione()),
        );
      },
      icon: const Icon(Icons.add),
    );
  }
}
