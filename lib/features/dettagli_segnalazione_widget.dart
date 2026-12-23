import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
//core
import 'package:flutter_application_1/core/config/api_config.dart';
import 'package:flutter_application_1/core/state/user_state.dart';
//data
import 'package:flutter_application_1/data/models/azione_dash_dto.dart';
import 'package:flutter_application_1/data/models/output_utenza_dto.dart';
import 'package:flutter_application_1/data/models/segnalazioni_operatore_dto.dart';
import 'package:flutter_application_1/data/services/api_handler.dart';
//widgets
import 'package:flutter_application_1/features/widgets/logout_button.dart';
import 'package:flutter_application_1/features/dettagli_azione_widget.dart';
import 'package:flutter_application_1/features/nuova_azione.dart';
import 'package:flutter_application_1/features/widgets/scroll_to_top_button.dart';

class DettagliSegnalazioneWidget extends StatefulWidget {
  final SegnalazioneOperatoreDto segnalazione;
  const DettagliSegnalazioneWidget({super.key, required this.segnalazione});

  @override
  State<DettagliSegnalazioneWidget> createState() =>
      _DettagliSegnalazioniWidgetState();
}

class _DettagliSegnalazioniWidgetState
    extends State<DettagliSegnalazioneWidget> {
  late final ApiHandler _handler;
  final String baseUri = ApiConfig.baseUri;
  late bool isLoading = false;
  late SegnalazioneOperatoreDto segnalazione;
  late List<AzioneDashDto> azioni = [];
  final ScrollController _scrollController = ScrollController();
  OutputUtenzaDto? user;

  @override
  void initState() {
    user = context.read<UserState>().currentUser;
    _handler = context.read<ApiHandler>();
    if (user != null) {
      segnalazione = widget.segnalazione;
      caricaAzioni();
    }
    super.initState();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> caricaAzioni() async {
    if (user == null) return;
    try {
      setState(() {
        isLoading = true;
      });
      final String endPoint =
          "utenze/${user!.id}/azioni?idSeg=${widget.segnalazione.id}";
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
    } catch (e /*, stackTrace*/) {
      // print("errore: $e");
      // print("stacktrace:$stackTrace");
    } finally {
      Future.pause(Duration(milliseconds: 500));
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> ricaricaSchermata() async {
    if (user == null) return;
    try {
      setState(() {
        isLoading = true;
      });
      final String segnalazioneEndpoint =
          "utenze/${user!.id}/segnalazioni/${widget.segnalazione.id}";
      final segnalazioneResponse = await _handler.authorizedRequest(
        method: "Get",
        endpoint: segnalazioneEndpoint,
      );
      final String azioniEndpoint =
          "utenze/${user!.id}/azioni?idSeg=${widget.segnalazione.id}";
      final azioniResponse = await _handler.authorizedRequest(
        method: "GET",
        endpoint: azioniEndpoint,
      );
      if (azioniResponse.statusCode >= 200 &&
          azioniResponse.statusCode <= 299 &&
          segnalazioneResponse.statusCode >= 200 &&
          segnalazioneResponse.statusCode <= 299) {
        final SegnalazioneOperatoreDto segnalazioneData =
            SegnalazioneOperatoreDto.fromJson(
              json.decode(segnalazioneResponse.body),
            );

        setState(() {
          segnalazione = segnalazioneData;
        });
        final List<dynamic> datiAzioni = json.decode(azioniResponse.body);
        azioni = datiAzioni
            .map((json) => AzioneDashDto.fromJson(json))
            .toList();
      }
    } catch (e /*, stackTrace*/) {
      // print(e);
      // print(stackTrace);
    } finally {
      await Future.pause(Duration(milliseconds: 500));
      setState(() {
        isLoading = false;
      });
    }
  }

  void creaNuovaAzione() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => NuovaAzione(segnalazione: segnalazione),
      ),
    );
  }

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
      bottomNavigationBar: MaterialButton(
        onPressed: ricaricaSchermata,
        color: Colors.green,
        textColor: Colors.white,
        padding: EdgeInsets.all(10),
        child: Text('Ricarica'),
      ),
      floatingActionButton: ScrollToTopButton(
        scrollController: _scrollController,
      ),
      body: SingleChildScrollView(
        controller: _scrollController,
        padding: const EdgeInsets.all(16),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: double.infinity,
              child: Card(
                elevation: 3,
                margin: const EdgeInsets.symmetric(vertical: 6),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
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

                      Text('Descrizione: ${segnalazione.descrizione}'),
                      Text('Tipologia: ${segnalazione.tipologia}'),
                      Text('Luogo: ${segnalazione.luogo}'),

                      Text(
                        'Data: ${segnalazione.dataSegnalazione.day}/'
                        '${segnalazione.dataSegnalazione.month}/'
                        '${segnalazione.dataSegnalazione.year}',
                      ),
                    ],
                  ),
                ),
              ),
            ),
            // Text(
            //   widget.segnalazione.azioniAttive
            //       ? 'Azioni attive'
            //       : 'Nessuna azione attiva',
            // ),
            const Divider(height: 32),
            ElevatedButton(
              onPressed: creaNuovaAzione,
              child: Text("Aggiungi nuova azione"),
            ),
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

                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: azioni.length,
                        itemBuilder: (context, index) {
                          final azione = azioni[index];
                          return InkWell(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => DettagliAzioneWidget(
                                    azione: azione,
                                    segnalazione: widget.segnalazione,
                                  ),
                                ),
                              );
                            },
                            child: Card(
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
                            ),
                          );
                        },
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
