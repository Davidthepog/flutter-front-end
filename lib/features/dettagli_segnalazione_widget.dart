import 'package:material_ui/material_ui.dart';
import 'package:flutter_application_1/data/models/segnalazioni_operatore_dto.dart';
import 'package:flutter_application_1/features/widgets/logout_button.dart';

class DettagliSegnalazioneWidget extends StatelessWidget {
  final SegnalazioneOperatoreDto segnalazione;
  const DettagliSegnalazioneWidget({super.key, required this.segnalazione});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Dettaglio segnalazione: ${segnalazione.id}"),
        centerTitle: true,
        actions: [LogoutButton()],
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Segnalazione #${segnalazione.id}',
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 16),

            Text('Descrizione: ${segnalazione.descrizione}'),
            Text('Tipologia: ${segnalazione.tipologia}'),
            Text('Luogo: ${segnalazione.luogo}'),

            Text(
              'Data: ${segnalazione.dataSegnalazione.day}/'
              '${segnalazione.dataSegnalazione.month}/'
              '${segnalazione.dataSegnalazione.year}',
            ),

            Text(
              segnalazione.azioniAttive
                  ? 'Azioni attive'
                  : 'Nessuna azione attiva',
            ),
          ],
        ),
      ),
    );
  }
}
