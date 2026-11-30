import 'dart:convert';

import 'package:flutter_application_1/data/models/azione_dash_dto.dart';
import 'package:flutter_application_1/data/models/output_utenza_dto.dart';
import 'package:flutter_application_1/features/users/widgets/user_card.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_application_1/data/models/segnalazioni_operatore_dto.dart';
import 'package:flutter_application_1/features/widgets/logout_button.dart';
import 'package:flutter_application_1/data/services/api_handler.dart';
import 'package:flutter_application_1/core/config/api_config.dart';
import 'package:flutter_application_1/core/state/user_state.dart';
import 'package:provider/provider.dart';

class DettagliSegnalazioneWidget extends StatefulWidget {
  final SegnalazioneOperatoreDto segnalazione;
  const DettagliSegnalazioneWidget({super.key, required this.segnalazione});

  @override
  State<DettagliSegnalazioneWidget> createState() =>
      _DettagliSegnalazioniWidgetState();
}

class _DettagliSegnalazioniWidgetState
    extends State<DettagliSegnalazioneWidget> {
  final ApiHandler _handler = ApiHandler();
  final String baseUri = ApiConfig.baseUri;
  late bool isLoading = false;
  late List<AzioneDashDto> azioni = [];
  OutputUtenzaDto? user;

  @override
  void initState() {
    user = context.read<UserState>().currentUser;
    if (user != null) {
      caricaAzioni();
    }
    super.initState();
  }

  Future<void> caricaAzioni() async {
    if (user == null) return;
    try {
      final String endPoint =
          "utenze/${user!.id}/azioni?idSeg=${widget.segnalazione.id}";
      isLoading = true;
      final response = await _handler.authorizedRequest(
        method: "GET",
        endpoint: endPoint,
      );
      if (response.statusCode >= 200 && response.statusCode <= 299) {
        final List<dynamic> datiAzioni = json.decode(response.body);
        azioni = datiAzioni
            .map((json) => AzioneDashDto.fromJson(json))
            .toList();
      }
    } catch (e, stackTrace) {
      print("errore: $e");
      print("stacktrace:$stackTrace");
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Dettaglio segnalazione: ${widget.segnalazione.id}"),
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
            SizedBox(
              width: double.infinity,
              child: Card(
                elevation: 3,
                margin: const EdgeInsets.symmetric(vertical: 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      "Operatore:\n ${user!.nome} ${user!.cognome}",
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Segnalazione #${widget.segnalazione.id}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text('Descrizione: ${widget.segnalazione.descrizione}'),
                    Text('Tipologia: ${widget.segnalazione.tipologia}'),
                    Text('Luogo: ${widget.segnalazione.luogo}'),

                    Text(
                      'Data: ${widget.segnalazione.dataSegnalazione.day}/'
                      '${widget.segnalazione.dataSegnalazione.month}/'
                      '${widget.segnalazione.dataSegnalazione.year}',
                    ),
                  ],
                ),
              ),
            ),
            // Text(
            //   widget.segnalazione.azioniAttive
            //       ? 'Azioni attive'
            //       : 'Nessuna azione attiva',
            // ),
            const Divider(height: 32),
            isLoading
                ? Center(child: CircularProgressIndicator())
                : azioni.isEmpty
                ? Text("Nessuna azione collegata a questa segnalazione")
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Azioni associate',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 12),

                      SizedBox(
                        height: 400,
                        child: ListView.builder(
                          itemCount: azioni.length,
                          itemBuilder: (context, index) {
                            final azione = azioni[index];

                            return Card(
                              elevation: 3,
                              margin: const EdgeInsets.symmetric(vertical: 6),
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Azione:${azione.nomeAzione}',
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text("Descrizione: ${azione.descrizione}"),
                                    Text(
                                      "Data di apertura: ${azione.dataAzione.day}/${azione.dataAzione.month}/${azione.dataAzione.year}",
                                    ),
                                    if (azione.dataModifica != null &&
                                        azione.dataModifica !=
                                            azione.dataChiusura)
                                      Text(
                                        "Data ultima modifica: ${azione.dataModifica!.day}/${azione.dataModifica!.month}/${azione.dataModifica!.year}",
                                      ),
                                    if (azione.dataChiusura != null)
                                      Text(
                                        "Data chiusura: ${azione.dataChiusura!.day}/${azione.dataChiusura!.month}/${azione.dataChiusura!.year}",
                                      ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),

            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}
