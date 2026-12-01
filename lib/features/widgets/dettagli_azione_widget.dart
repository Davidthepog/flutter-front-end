import 'package:material_ui/material_ui.dart';
//widgets
import 'package:flutter_application_1/features/dettagli_segnalazione_widget.dart';
import 'package:flutter_application_1/features/widgets/logout_button.dart';
//core
import 'package:flutter_application_1/core/config/api_config.dart';
import 'package:flutter_application_1/core/state/user_state.dart';
//data and services
import 'package:flutter_application_1/data/models/segnalazioni_operatore_dto.dart';
import 'package:flutter_application_1/data/models/azione_dash_dto.dart';
import 'package:flutter_application_1/data/models/output_utenza_dto.dart';
import 'package:flutter_application_1/data/services/api_handler.dart';

import 'package:provider/provider.dart';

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
  final String baseUri = ApiConfig.baseUri;
  late bool isLoading = false;
  OutputUtenzaDto? user;

  @override
  void initState() {
    user = context.read<UserState>().currentUser;
    _handler = context.read<ApiHandler>();
    super.initState();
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
      body: SingleChildScrollView(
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
                    Text('Stato ID: ${widget.azione.idStato}'),

                    const SizedBox(height: 12),

                    Text(
                      'Descrizione: ${widget.azione.descrizione ?? "Non disponibile"}',
                    ),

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
