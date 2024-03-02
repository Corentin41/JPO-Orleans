import 'package:app_jpo_orleans/recherche.dart';
import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'Models/composante.dart';
import 'Models/batiment.dart';
import 'package:app_jpo_orleans/load_json.dart';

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
  var jsonData;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    LoadJson().loadJsonAsset();
  }

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: RechercheScreen(),
      ),
    );
  }
}
