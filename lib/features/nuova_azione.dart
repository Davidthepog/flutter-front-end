import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

//core-services
import 'package:flutter_application_1/core/constants/database_enums.dart';
import 'package:flutter_application_1/core/state/user_state.dart';
import 'package:flutter_application_1/data/services/api_handler.dart';
//data
import 'package:flutter_application_1/data/models/azione_dash_dto.dart';
import 'package:flutter_application_1/data/models/input_azione_dto.dart';
import 'package:flutter_application_1/data/models/segnalazioni_operatore_dto.dart';
//widgets
import 'package:flutter_application_1/features/dettagli_azione_widget.dart';

class NuovaAzione extends StatefulWidget {
  final SegnalazioneOperatoreDto segnalazione;
  const NuovaAzione({super.key, required this.segnalazione});

  @override
  State<NuovaAzione> createState() => _NuovaAzioneState();
}

class _NuovaAzioneState extends State<NuovaAzione> {
  late final ApiHandler _handler;
  final _formKey = GlobalKey<FormState>();

  //controller del form
  final _nomeController = TextEditingController();
  final _descrizioneController = TextEditingController();

  String? _idempotencyKey;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _handler = context.read<ApiHandler>();
  }

  @override
  void dispose() {
    _nomeController.dispose();
    _descrizioneController.dispose();
    super.dispose();
  }

  Future<void> _postAzione() async {
    if (_isSubmitting) return;
    _isSubmitting = true;
    if (!_formKey.currentState!.validate()) return;
    _idempotencyKey ??= const Uuid().v4();
    final userId = context.read<UserState>().currentUser!.id;
    final dto = InputAzioneDto(
      idSegnalazione: widget.segnalazione.id,
      idStato: Stato.ricevuta.id,
      nomeAzione: _nomeController.text.trim(),
      descrizione: _descrizioneController.text.trim(),
    );
    try {
      final postResponse = await _handler.authorizedRequest(
        method: "POST",
        endpoint: "utenze/$userId/azioni",
        body: dto.toJson(),
        idempotencyKey: _idempotencyKey,
      );
      if (!mounted) return;
      if (postResponse.statusCode >= 200 && postResponse.statusCode <= 299) {
        final nuovaAzione = AzioneDashDto.fromJson(
          json.decode(postResponse.body),
        );

        print(postResponse.body);

        _idempotencyKey = null;

        Navigator.of(context).pop();
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => DettagliAzioneWidget(
              azione: nuovaAzione,
              segnalazione: widget.segnalazione,
            ),
          ),
        );
      } else {
        throw Exception('Errore HTTP: ${postResponse.statusCode}');
      }
      //TODO implementare corpo
    } catch (e, stacktrace) {
      if (!mounted) return;
      print(e);
      print(stacktrace);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Errore durante l\'invio: $e')));
    } finally {
      //TODO implementare finally
      Future.pause(Duration(milliseconds: 500));
      setState(() {
        _isSubmitting = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    //TODO implementare form e aspetto
    return Scaffold(
      appBar: AppBar(title: Text("Crea nuova azione")),
      body: Padding(
        padding: const EdgeInsets.all(8),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _nomeController,
                keyboardType: TextInputType.text,
                decoration: const InputDecoration(
                  labelText: "Azione",
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return "Inserire nome azione";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descrizioneController,
                decoration: const InputDecoration(
                  labelText: "Descrizione",
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return "Inserisci descrizione dell'operazione";
                  }
                  return null;
                },
              ),
              ElevatedButton(
                onPressed: _isSubmitting ? null : _postAzione,
                child: Text("Invia"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
