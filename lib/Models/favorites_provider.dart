import 'package:app_jpo_orleans/Models/composanteModel.dart';
import 'package:app_jpo_orleans/load_json.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../notifications_service.dart';
import 'eventModel.dart';

// Classe pour gérer les favoris et pour notifier les observateurs des changements
class FavoritesProvider extends ChangeNotifier {
  List<String> _favorites = []; // Liste des id des favoris



  // Récupérer les favoris
  Future<List<String>> getFavorites() async {
    if (_favorites.isEmpty) {
      final prefs = await SharedPreferences.getInstance(); // Récupérer les prefs
      
      _favorites = prefs.getStringList('favorites') ?? []; // Récupérer les favoris   
    }
    
    return _favorites;
  }

  // Vérifier si un élément est en favori
  bool isFavorite(String componentId) {
    return _favorites.contains(componentId);
  }

  // Ajouter un favori
  Future<void> addToFavorites(String componentId) async {
    if (!_favorites.contains(componentId)) { // Si l'élément n'est pas déjà en favori
      _favorites.add(componentId); // Ajouter l'élément aux favoris
      notifyListeners();
      await _saveFavorites(); // Sauvegarder les favoris

      // Récupérer les informations de l'évènement
      await LoadJson().loadJsonAsset().then((jsonData) async {
        // Pour chaque évènements dans le JSON vérifier s'il contient l'ID de notre évent en favoris
        var eventJSON = jsonData['evenements'].firstWhere((event) => event['id'] == int.parse(componentId), orElse: () => null);
        EventModel event = EventModel.fromJson(eventJSON);
        // Pour chaque composante dans le JSON récupérer la composante liée à notre évent
        var composanteJson = jsonData['composantes'].firstWhere((composante) => composante['id'] == int.parse(event.composante), orElse: () => null);
        ComposanteModel composante = ComposanteModel.fromJson(composanteJson);

        // Programmer les notifications pour cet évènement
        for(var i = 0; i < event.time.length; i++) {
          // Récupérer la date du jour et de début de l'évènement
          DateTime now = DateTime.now();
          DateTime dateTime = DateTime.parse(event.time[i]['from']);

          // Programmer une notif seulement si l'évènement est à venir
          if (DateTime.utc(now.year, now.month, now.day, now.hour, now.minute).isBefore(dateTime)) {
            // Pour avoir un notifID unique pour chaque notif on va concaténer l'id de l'évent et l'index de la date à venir
            // ex : pour l'évent 349 qui a 2 dates à venir on aura les notifID 3491 et 3492
            var notifID = int.parse('${event.id}$i');

            // Appel à la fonction pour programmer une notification
            await NotificationService().scheduleNotification(
              notifID: notifID,
              eventID: event.id.toString(),
              title: event.title,//'Rappel évènement',
              body: 'Un évènement va bientôt commencer',
              scheduledNotificationDateTime: dateTime
            );

            // Enregister les notifications pour cet évènement en SharedPrefs
            NotificationService().savePendingNotifs(event.id.toString());
          }
        }
      });
    }
  }

  // Enlever un favori
  Future<void> removeFromFavorites(String componentId) async {
    _favorites.remove(componentId); // Enlever l'élément des favoris
    notifyListeners();
    await _saveFavorites(); // Sauvegarder les favoris

    // Récupérer les informations de l'évènement
    await LoadJson().loadJsonAsset().then((jsonData) {
      // Pour chaque évènements dans le JSON vérifier s'il contient l'ID de notre évent en favoris
      var eventJSON = jsonData['evenements'].firstWhere((event) => event['id'] == int.parse(componentId), orElse: () => null);
      EventModel event = EventModel.fromJson(eventJSON);
      // Pour chaque composante dans le JSON récupérer la composante liée à notre évent
      var composanteJson = jsonData['composantes'].firstWhere((composante) => composante['id'] == int.parse(event.composante), orElse: () => null);
      ComposanteModel composante = ComposanteModel.fromJson(composanteJson);

      // Déprogrammer les notifications pour cet évènement
      NotificationService().cancel(event.id.toString());
    });
  }

  // Sauvegarder les favoris dans SharedPreferences
  Future<void> _saveFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('favorites', _favorites);
  }
}
