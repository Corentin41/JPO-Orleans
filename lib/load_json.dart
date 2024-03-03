import 'dart:convert';
import 'package:flutter/services.dart';

class LoadJson{ // Classe pour charger les données du JSON

  // Charger les données du JSON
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

}