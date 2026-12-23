import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

//core-services
import 'package:flutter_application_1/core/state/user_state.dart';
import 'package:flutter_application_1/data/services/api_handler.dart';
// import 'package:flutter_application_1/core/constants/database_enums.dart';
//data
import 'package:flutter_application_1/data/models/output_utenza_dto.dart';
import 'package:flutter_application_1/data/models/segnalazioni_operatore_dto.dart';
//widgets
import 'package:flutter_application_1/features/dettagli_segnalazione_widget.dart';
import 'package:flutter_application_1/features/widgets/logout_button.dart';
import 'package:flutter_application_1/features/widgets/crea_segnalazione_button.dart';
import 'package:flutter_application_1/features/widgets/scroll_to_top_button.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});
  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  late final ApiHandler _apiHandler;
  final ScrollController _scrollController = ScrollController();
  late List<SegnalazioneOperatoreDto> segnalazioni = [];
  late bool isLoading = false;
  OutputUtenzaDto? user;

  @override
  void initState() {
    super.initState();
    user = context.read<UserState>().currentUser;
    _apiHandler = context.read<ApiHandler>();
    if (user != null) {
      caricaDashboard();
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void caricaDashboard() async {
    setState(() {
      isLoading = true;
    });
    if (user == null) return;

    try {
      final segnalazioniResponse = await _apiHandler.authorizedRequest(
        method: "GET",
        endpoint: "utenze/${user!.id}/segnalazioni?dash=true",
      );
      if (segnalazioniResponse.statusCode >= 200 &&
          segnalazioniResponse.statusCode <= 299) {
        final List<dynamic> datiSegnalazioni = json.decode(
          segnalazioniResponse.body,
        );

        segnalazioni = datiSegnalazioni
            .map((json) => SegnalazioneOperatoreDto.fromJson(json))
            .toList();
      }
      setState(() {});
    } catch (e) {
      segnalazioni = [];
    } finally {
      Future.pause(Duration(milliseconds: 500));
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Dashboard"),
        centerTitle: true,
        actions: [LogoutButton()],
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      bottomNavigationBar: MaterialButton(
        onPressed: caricaDashboard,
        color: Colors.green,
        textColor: Colors.white,
        padding: EdgeInsets.all(10),
        child: Text('Ricarica'),
      ),
      floatingActionButton: ScrollToTopButton(
        scrollController: _scrollController,
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : segnalazioni.isEmpty
          ? Text("Nessuna segnalazione da leggere, crea nuova?")
          : Column(
              children: [
                // const Padding(
                //   padding: EdgeInsets.all(16),
                //   child: Row(
                //     children: [
                //       CreaSegnalazioneButton(),
                //       Text(
                //         'Segnalazioni:',
                //         style: TextStyle(
                //           fontSize: 20,
                //           fontWeight: FontWeight.bold,
                //         ),
                //       ),
                //     ],
                //   ),
                // ),
                SizedBox(
                  width: double.infinity,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: CreaSegnalazioneButton(),
                      ),
                      const Text(
                        'Segnalazioni:',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    controller: _scrollController,
                    itemCount: segnalazioni.length,
                    itemBuilder: (context, index) {
                      final segnalazione = segnalazioni[index];
                      return InkWell(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => DettagliSegnalazioneWidget(
                                segnalazione: segnalazione,
                              ),
                            ),
                          );
                        },
                        child: Card(
                          elevation: 3,
                          margin: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Titolo e stato
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        'Segnalazione: ${segnalazione.descrizione}',
                                        style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    Chip(label: Text(segnalazione.tipologia)),
                                  ],
                                ),

                                const SizedBox(height: 8),

                                // Descrizione
                                // Text(
                                //   segnalazione.descrizione,
                                //   style: const TextStyle(fontSize: 15),
                                // ),
                                // const SizedBox(height: 12),

                                // Luogo
                                Row(
                                  children: [
                                    const Icon(Icons.location_on, size: 18),
                                    const SizedBox(width: 6),
                                    Expanded(child: Text(segnalazione.luogo)),
                                  ],
                                ),

                                const SizedBox(height: 8),

                                // Data
                                Row(
                                  children: [
                                    const Icon(Icons.calendar_today, size: 18),
                                    const SizedBox(width: 6),
                                    Text(
                                      '${segnalazione.dataSegnalazione.day}/'
                                      '${segnalazione.dataSegnalazione.month}/'
                                      '${segnalazione.dataSegnalazione.year}',
                                    ),
                                  ],
                                ),

                                const Divider(height: 24),

                                // Stato azioni
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      segnalazione.azioniAttive
                                          ? 'Azioni attive'
                                          : 'Nessuna azione attiva',
                                    ),
                                    if (segnalazione.idAzioneAttiva != null)
                                      Text(
                                        'Azione #${segnalazione.idAzioneAttiva}',
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }
}
