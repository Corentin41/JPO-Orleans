import 'package:shared_preferences/shared_preferences.dart';

class Favorites{ // Classe pour gerer les favoris

  // Récupérer les favoris
  static Future<List<String>> getFavorites() async {
    final prefs = await SharedPreferences.getInstance();

    //ajoute des event dans prefs pour tester
    prefs.setStringList('favorites', ['333', '347', '257', '234']);;

    return prefs.getStringList('favorites') ?? [];
  }

  // Ajouter un favori
  static Future<void> addToFavorites(String componentId) async {
    final prefs = await SharedPreferences.getInstance(); // Récupérer les prefs
    List<String> favorites = await getFavorites(); // Récupérer les favoris
    favorites.add(componentId); // Ajouter le favori
    await prefs.setStringList('favorites', favorites); // Sauvegarder les favoris
  }

  // Enlever un favori
  static Future<void> removeFromFavorites(String componentId) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> favorites = await getFavorites();
    favorites.remove(componentId);
    await prefs.setStringList('favorites', favorites);
  }

}