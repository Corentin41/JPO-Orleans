import 'package:app_jpo_orleans/accueil.dart';
import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'Models/composante.dart';
import 'Models/batiment.dart';
import 'package:app_jpo_orleans/load_json.dart';
import 'package:shared_preferences/shared_preferences.dart';


Future<void> main() async {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => MyAppState();
}

class MyAppState extends State<MyApp> {

  // Charger les données du JSON
  late Map<String, dynamic> jsonData = {}; // Map pour stocker les données du JSON

  @override
  void initState() {
    super.initState();

    // TODO : Code pour tester les favoris
    final prefs = SharedPreferences.getInstance();
    prefs.then((value) {
      if(value.getStringList('favorites') == null){ // Si les favoris n'existent pas
        value.setStringList('favorites', ['333', '347', '257', '234']);
      }
    });

    LoadJson().loadJsonAsset().then((value) { // Charger les données du JSON
      setState(() {
        jsonData = value; // Stocker les données du JSON dans jsonData
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: AccueilScreen(jsonData: jsonData), // Passer les données du JSON à la page d'accueil
      ),
    );
  }
}
