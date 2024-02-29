import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'Models/composante.dart';
import 'Models/batiment.dart';

Future<void> main() async {
  runApp(MyApp());
}

class MyApp extends StatefulWidget {
  @override
  State<MyApp> createState() => MyAppState();
}

class MyAppState extends State<MyApp> {

  // Charger les données du JSON
  var jsonData;
  Future<void> loadJsonAsset() async {
    final String jsonString = await rootBundle.loadString('assets/json/data.json');
    Map<String, dynamic> map = jsonDecode(jsonString) as Map<String, dynamic>;
    var composantes = map['composantes'];
    var events = map['evenements'];

    /*for (var composante in composantes) {
      print(composante['fullName']);
    }*/

    for (var event in events) {
      print(event['title']);
    }

  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    loadJsonAsset();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: Column(


          // Les enfants qui composent la page d'accueil
          children: <Widget>[


            // Premier enfant : un Text
            Expanded(
              child: Container(
                alignment: Alignment.center,
                child:
                Text("Mettre les caroussels ici"),
                //Text(jsonData['version']),
              ),
            ),



            // Deuxieme enfant : la SearchBar
            Container(
              height: 50,
              width: double.maxFinite,
              padding: const EdgeInsets.all(8.0),
              margin:
                  const EdgeInsets.only(left: 10.0, right: 10.0, bottom: 20.0),
              child: SearchAnchor(
                builder: (BuildContext context, SearchController controller) {
                  return SearchBar(
                    hintText: "Rechercher...",
                    controller: controller,
                    padding: const MaterialStatePropertyAll<EdgeInsets>(
                        EdgeInsets.symmetric(horizontal: 16.0)),
                    onTap: () {
                      controller.openView();
                    },
                    onChanged: (_) {
                      controller.openView();
                    },
                    leading: const Icon(Icons.search),
                  );
                },
                suggestionsBuilder:
                    (BuildContext context, SearchController controller) {
                  return List<ListTile>.generate(5, (int index) {
                    final String item = 'item $index';
                    return ListTile(
                      title: Text(item),
                      onTap: () {
                        setState(() {
                          controller.closeView(item);
                        });
                      },
                    );
                  });
                },
              ),
            )
          ],
        ),
      ),
    );
  }
}
