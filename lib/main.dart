import 'package:app_jpo_orleans/Models/favorites_provider.dart';
import 'package:app_jpo_orleans/accueil.dart';
import 'package:flutter/material.dart';
import 'dart:async';
import 'package:app_jpo_orleans/load_json.dart';
import 'package:provider/provider.dart';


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

    LoadJson().loadJsonAsset().then((value) { // Charger les données du JSON
      setState(() {
        jsonData = value; // Stocker les données du JSON dans jsonData
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider( // Utiliser ChangeNotifierProvider pour gérer les favoris
      create: (context) => FavoritesProvider(), // Créer une instance de FavoritesProvider
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          body: AccueilScreen(jsonData: jsonData), // Passer les données du JSON à la page d'accueil
        ),
      ),
    );
  }
}