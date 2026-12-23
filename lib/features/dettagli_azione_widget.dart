import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

//core-services
import 'package:flutter_application_1/core/config/api_config.dart';
import "package:flutter_application_1/core/constants/database_enums.dart";
import 'package:flutter_application_1/core/state/user_state.dart';
import 'package:flutter_application_1/data/services/api_handler.dart';
//data
import 'package:flutter_application_1/data/models/segnalazioni_operatore_dto.dart';
import 'package:flutter_application_1/data/models/azione_dash_dto.dart';
import 'package:flutter_application_1/data/models/output_utenza_dto.dart';
//widgets
import 'package:flutter_application_1/features/dettagli_segnalazione_widget.dart';
import 'package:flutter_application_1/features/widgets/logout_button.dart';
import 'package:flutter_application_1/features/widgets/scroll_to_top_button.dart';

class DettagliAzioneWidget extends StatefulWidget {
  final SegnalazioneOperatoreDto segnalazione;
  final AzioneDashDto azione;
  const DettagliAzioneWidget({
    super.key,
    required this.azione,
    required this.segnalazione,
  });

  @override
  State<DettagliAzioneWidget> createState() => _DettagliAzioneWidgetState();
}

class _DettagliAzioneWidgetState extends State<DettagliAzioneWidget> {
  late final ApiHandler _handler;
  final ScrollController _scrollController = ScrollController();
  final String baseUri = ApiConfig.baseUri;
  late bool isLoading = false;
  OutputUtenzaDto? user;
  late List<OutputUtenzaDto> manutentori = [];

  @override
  void initState() {
    super.initState();
    user = context.read<UserState>().currentUser;
    _handler = context.read<ApiHandler>();
    if (user != null) {
      caricaManutentori();
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> caricaManutentori() async {
    // final userId = context.read<UserState>().currentUser!.id;
    // trovare il modo semanticamente corretto di identificare una chiamata api
    // per ottenere i manutentori collegati all'azione
    final endpoint = "utenze?idAz=${widget.azione.id}";
    final response = await _handler.authorizedRequest(
      method: "GET",
      endpoint: endpoint,
    );
    if (response.statusCode >= 200 && response.statusCode <= 299) {
      // print(response.body);
      final List<dynamic> manutentoriData = json.decode(response.body);
      manutentori = manutentoriData
          .map((json) => OutputUtenzaDto.fromJson(json))
          .toList();
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Dettagli azione # ${widget.azione.id}:\n${widget.azione.descrizione}',
        ),
        centerTitle: true,
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        actions: [LogoutButton()],
      ),
      // bottomNavigationBar: ,
      floatingActionButton: ScrollToTopButton(
        scrollController: _scrollController,
      ),
      body: SingleChildScrollView(
        controller: _scrollController,
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              elevation: 3,
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => DettagliSegnalazioneWidget(
                        segnalazione: widget.segnalazione,
                      ),
                    ),
                  );
                },
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Segnalazione associata',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const Divider(height: 24),

                      Text(
                        'ID segnalazione: '
                        '${widget.azione.idSegnalazione}',
                      ),

                      const SizedBox(height: 12),

                      Text(
                        'Descrizione: '
                        '${widget.azione.descrizioneSegnalazione}',
                      ),

                      const SizedBox(height: 16),

                      const Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(
                            'Visualizza segnalazione',
                            style: TextStyle(
                              color: Colors.green,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(width: 8),
                          Icon(Icons.arrow_forward, color: Colors.green),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 16),
            Card(
              elevation: 3,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.azione.nomeAzione,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const Divider(height: 24),

                    // Text('ID azione: ${widget.azione.id}'),

                    // const SizedBox(height: 12),
                    Chip(
                      backgroundColor: switch (widget.azione.idStato) {
                        1 => Colors.yellow,
                        2 || 4 => Colors.lightBlue,
                        5 => Colors.green,
                        _ => Colors.red,
                      },
                      label: Text(
                        'Stato: ${Stato.fromId(widget.azione.idStato).stato}',
                      ),
                    ),

                    const SizedBox(height: 12),

                    Text('Descrizione: ${widget.azione.descrizione}'),

                    const SizedBox(height: 12),

                    Text(
                      'Data apertura: '
                      '${widget.azione.dataAzione.day}/'
                      '${widget.azione.dataAzione.month}/'
                      '${widget.azione.dataAzione.year}',
                    ),

                    if (widget.azione.dataModifica != null &&
                        widget.azione.dataModifica !=
                            widget.azione.dataChiusura) ...[
                      const SizedBox(height: 12),
                      Text(
                        'Ultima modifica: '
                        '${widget.azione.dataModifica!.day}/'
                        '${widget.azione.dataModifica!.month}/'
                        '${widget.azione.dataModifica!.year}',
                      ),
                    ],

                    if (widget.azione.dataChiusura != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        'Data chiusura: '
                        '${widget.azione.dataChiusura!.day}/'
                        '${widget.azione.dataChiusura!.month}/'
                        '${widget.azione.dataChiusura!.year}',
                      ),
                    ],
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: manutentori.length,
                      itemBuilder: (context, index) {
                        final manutentore = manutentori[index];
                        // print(manutentore);
                        return Card(
                          child: ListTile(
                            title: Text(
                              "${manutentore.cognome} ${manutentore.nome}",
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
