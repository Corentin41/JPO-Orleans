import 'package:shared_preferences/shared_preferences.dart';

class Favorites{ // Classe pour gerer les favoris
  static const _keyFavorites = 'favorites';

  static Future<List<String>> getFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_keyFavorites) ?? [];
  }

  static Future<void> addToFavorites(String componentId) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> favorites = await getFavorites();
    favorites.add(componentId);
    await prefs.setStringList(_keyFavorites, favorites);
  }

  static Future<void> removeFromFavorites(String componentId) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> favorites = await getFavorites();
    favorites.remove(componentId);
    await prefs.setStringList(_keyFavorites, favorites);
  }

}