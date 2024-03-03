import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'Models/composante.dart';
import 'Models/batiment.dart';

class AccueilScreen extends StatefulWidget { // page d'accueil
  const AccueilScreen({super.key});

  @override
  _AccueilScreenState createState() => _AccueilScreenState();
}

class _AccueilScreenState extends State<AccueilScreen> {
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
                const Text("Mettre les caroussels ici"),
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
        )
      ),
    );
  }
}