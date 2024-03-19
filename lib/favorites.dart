import 'package:shared_preferences/shared_preferences.dart';

class Favorites{ // Classe pour gerer les favoris

  // Récupérer les favoris
  static Future<List<String>> getFavorites() async {
    final prefs = await SharedPreferences.getInstance(); // Récupérer les prefs

    return prefs.getStringList('favorites') ?? []; // Récupérer les favoris ou une liste vide
  }

  static Future<bool> isFavorite(String componentId) {
    return getFavorites().then((value) => value.contains(componentId)); // Vérifier si l'event est dans les favoris
  }

  // Ajouter un favori
  static Future<void> addToFavorites(String componentId) async {
    final prefs = await SharedPreferences.getInstance(); // Récupérer les prefs
    List<String> favorites = await getFavorites(); // Récupérer les favoris

    if(!favorites.contains(componentId)) {
      favorites.add(componentId); // Ajouter l'event des favoris
    }

    await prefs.setStringList('favorites', favorites); // Sauvegarder les favoris
  }

  // Enlever un favori
  static Future<void> removeFromFavorites(String componentId) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> favorites = await getFavorites();

    favorites.remove(componentId); // Enlever l'event des favoris

    await prefs.setStringList('favorites', favorites);
  }

}