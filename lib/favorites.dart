import 'package:shared_preferences/shared_preferences.dart';

class Favorites{ // Classe pour gerer les favoris

  static Future<List<String>> getFavorites() async {
    final prefs = await SharedPreferences.getInstance();

    //ajoute event 333 pour tester
    prefs.setStringList('favorites', ['333']);

    return prefs.getStringList('favorites') ?? [];
  }

  static Future<void> addToFavorites(String componentId) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> favorites = await getFavorites();
    favorites.add(componentId);
    await prefs.setStringList('favorites', favorites);
  }

  static Future<void> removeFromFavorites(String componentId) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> favorites = await getFavorites();
    favorites.remove(componentId);
    await prefs.setStringList('favorites', favorites);
  }

}