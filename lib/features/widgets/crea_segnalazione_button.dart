import 'package:flutter_application_1/features/nuova_segnalazione.dart';
import 'package:material_ui/material_ui.dart';

class CreaSegnalazioneButton extends StatelessWidget {
  const CreaSegnalazioneButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsetsGeometry.all(16),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.green,
          borderRadius: BorderRadius.circular(4),
        ),
        child: IconButton(
          tooltip: "Crea nuova segnalazione",
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const NuovaSegnalazione(),
              ),
            );
          },
          icon: const Icon(Icons.add, color: Colors.white),
        ),
      ),
    );
  }
}
