import 'dart:convert';
import 'package:flutter/services.dart';

class LoadJson{ // Classe pour charger les données du JSON

  // Charger les données du JSON
  Future<Map<String, dynamic>> loadJsonAsset() async {
    
    final String jsonString = await rootBundle.loadString('assets/json/data.json');
    Map<String, dynamic> map = jsonDecode(jsonString) as Map<String, dynamic>;
    // var composantes = map['composantes']; // variable temporaire pour tester la fonction
    // var events = map['evenements'];

    // for (var event in events) {
    //   print(event['id']);
    // }

    return map;
  }

}