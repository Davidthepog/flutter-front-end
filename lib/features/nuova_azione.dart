import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

//core-services
import 'package:flutter_application_1/core/constants/database_enums.dart';
import 'package:flutter_application_1/core/state/user_state.dart';
import 'package:flutter_application_1/data/services/api_handler.dart';
//data
import 'package:flutter_application_1/data/models/input_azione_dto.dart';

class NuovaAzione extends StatefulWidget {
  const NuovaAzione({super.key});

  @override
  State<NuovaAzione> createState() => _NuovaAzioneState();
}

class _NuovaAzioneState extends State<NuovaAzione> {
  late final ApiHandler _handler;
  final _formKey = GlobalKey<FormState>();

  //controller del form
  final _nomeController = TextEditingController();
  final _descrizioneController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _handler = context.read<ApiHandler>();
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> _postAzione() async {
    try {
      //TODO implementare corpo
    } catch (e) {
      //TODO implementare catch
    } finally {
      //TODO implementare finally
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card();
  }
}
