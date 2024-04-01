import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Classe pour gérer les favoris
class FavoritesProvider extends ChangeNotifier {
  List<String> _favorites = []; // Liste des id des favoris

  // Récupérer les favoris
  Future<List<String>> getFavorites() async {
    if (_favorites.isEmpty) {
      final prefs = await SharedPreferences.getInstance(); // Récupérer les prefs
      
      _favorites = prefs.getStringList('favorites') ?? []; // Récupérer les favoris
      notifyListeners(); // Notifier les listeners du changement
      
    }

    print("Favorites: $_favorites");
    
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
    }
  }

  // Enlever un favori
  Future<void> removeFromFavorites(String componentId) async {
    _favorites.remove(componentId); // Enlever l'élément des favoris
    notifyListeners();
    await _saveFavorites(); // Sauvegarder les favoris
  }

  // Sauvegarder les favoris dans SharedPreferences
  Future<void> _saveFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('favorites', _favorites);
  }
}
