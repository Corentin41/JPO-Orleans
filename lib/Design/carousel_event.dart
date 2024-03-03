import 'package:flutter/material.dart';
import 'package:app_jpo_orleans/Design/app_colors.dart';
import 'package:app_jpo_orleans/favorites.dart';

class CarouselEvent extends StatelessWidget {
  final String name; // nom de l'événement
  final String image; // image de l'événement
  final int id; // id de l'événement
  final bool isFavorite; // est-ce que l'événement est en favoris
  final Function onTap; // action à faire sur l'item

  const CarouselEvent({
    required this.name,
    required this.image,
    required this.id,
    required this.isFavorite,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onTap(),
      child: Container(
        width: 150,
        constraints: const BoxConstraints(minHeight: 150.0), // Taille minimale de l'item
        margin: const EdgeInsets.symmetric(horizontal: 10.0), // Marge de l'item
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.center, // Alignement du contenu
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8.0),
                  child: Image.asset(
                    image,
                    width: 100.0,
                    height: 100.0,
                    fit: BoxFit.cover,
                  ),
                ),

                const SizedBox(height: 10.0),

                Text(
                  name.length > 30 ? '${name.substring(0, 30)}...' : name, // garde que les 20 premiers caractères du nom de l'événement
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 14.0, fontWeight: FontWeight.bold, color: AppColors.bleuOrleans),
                ),
              ],
            ),
            if (isFavorite) // Si l'événement est en favoris
              Positioned( // Bouton pour enlever l'événement des favoris
                top: 0,
                right: 20,
                child: IconButton(
                  icon: const Icon(Icons.favorite, color: AppColors.bleuOrleans),
                  onPressed: () { 
                    Favorites.removeFromFavorites(id.toString()); // Enlever l'événement des favoris
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}
