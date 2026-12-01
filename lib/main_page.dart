// import 'package:flutter/material.dart';
import 'package:flutter_application_1/features/users/widgets/user_card.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_application_1/data/services/api_handler.dart';
// import 'package:flutter_application_1/model.dart';
import 'package:flutter_application_1/data/models/output_utenza_dto.dart';
import 'package:provider/provider.dart';

class MainPage extends StatefulWidget {
  const MainPage({super.key});
  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  late final ApiHandler _apiHandler;
  late List<OutputUtenzaDto> data = [];
  void getData() async {
    data = await _apiHandler.getUserData();
    setState(() {});
  }

  @override
  void initState() {
    _apiHandler = context.read<ApiHandler>();
    getData();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("APISTAGISTI"),
        centerTitle: true,
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      bottomNavigationBar: MaterialButton(
        color: Colors.teal,
        textColor: Colors.white,
        padding: const EdgeInsets.all(10),
        onPressed: getData,
        child: const Text('Refresh'),
      ),
      body: data.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                const Text(
                  "shish",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                ListView.builder(
                  shrinkWrap: true,
                  itemCount: data.length,
                  itemBuilder: (BuildContext context, int index) {
                    final OutputUtenzaDto utenza = data[index];
                    return UserCard(utenza: utenza);
                  },
                ),
              ],
            ),
    );
  }
}
