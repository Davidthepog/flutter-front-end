import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
//core-services
import 'package:flutter_application_1/core/constants/database_enums.dart';
import 'package:flutter_application_1/core/state/user_state.dart';
import 'package:flutter_application_1/data/services/api_handler.dart';
//data
import 'package:flutter_application_1/data/models/post_segnalazione_dto.dart';
import 'package:flutter_application_1/data/models/segnalazioni_operatore_dto.dart';
//widgets
import 'package:flutter_application_1/features/dettagli_segnalazione_widget.dart';

class NuovaSegnalazione extends StatefulWidget {
  const NuovaSegnalazione({super.key});

  @override
  State<NuovaSegnalazione> createState() => _NuovaSegnalazioneState();
}

class _NuovaSegnalazioneState extends State<NuovaSegnalazione> {
  late final ApiHandler _apiHandler;
  final _formKey = GlobalKey<FormState>();

  final _luogoController = TextEditingController();
  final _descrizioneController = TextEditingController();
  int? idTipologia;
  String? _idempotencyKey;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _apiHandler = context.read<ApiHandler>();
  }

  @override
  void dispose() {
    _descrizioneController.dispose();
    _luogoController.dispose();
    super.dispose();
  }

  Future<void> _postSegnalazione() async {
    if (_isSubmitting) return;
    _isSubmitting = true;
    if (!_formKey.currentState!.validate()) return;
    _idempotencyKey ??= const Uuid().v4();
    final userId = context.read<UserState>().currentUser!.id;
    final dto = PostSegnalazioneDto(
      idUtenza: userId,
      idTipologia: idTipologia!,
      luogo: _luogoController.text.trim(),
      descrizione: _descrizioneController.text.trim(),
    );
    try {
      final postResponse = await _apiHandler.authorizedRequest(
        method: "POST",
        endpoint: "utenze/$userId/segnalazioni",
        body: dto.toJson(),
        idempotencyKey: _idempotencyKey,
      );
      if (!mounted) return;
      if (postResponse.statusCode >= 200 && postResponse.statusCode <= 299) {
        final nuovaSegnalazione = SegnalazioneOperatoreDto.fromJson(
          json.decode(postResponse.body),
        );

        _idempotencyKey = null;

        Navigator.of(context).pop();
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) =>
                DettagliSegnalazioneWidget(segnalazione: nuovaSegnalazione),
          ),
        );
      } else {
        throw Exception('Errore HTTP: ${postResponse.statusCode}');
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Errore durante l\'invio: $e')));
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Crea nuova segnalazione"), centerTitle: true),
      body: Padding(
        padding: const EdgeInsets.all(8),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _descrizioneController,
                keyboardType: TextInputType.text,
                decoration: const InputDecoration(
                  labelText: "Descrizione",
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return "Inserire descrizione";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _luogoController,
                decoration: const InputDecoration(
                  labelText: "Luogo",
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Inserisci luogo della segnalazione';
                  }
                  return null;
                },
              ),
              DropdownButtonFormField<Tipologia>(
                decoration: InputDecoration(
                  labelText: "Tipologia",
                  border: OutlineInputBorder(),
                ),
                items: Tipologia.values.map((tipologia) {
                  return DropdownMenuItem<Tipologia>(
                    value: tipologia,
                    child: Text(tipologia.tipologia),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    idTipologia = value?.id;
                  });
                },
                validator: (value) {
                  if (value == null) {
                    return "Selezionare tipologia";
                  }
                  return null;
                },
              ),

              ElevatedButton(
                onPressed: _isSubmitting ? null : _postSegnalazione,
                child: Text("Invia"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
