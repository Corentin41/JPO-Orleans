import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:app_jpo_orleans/Design/app_colors.dart';
import 'package:app_jpo_orleans/favorites.dart';

class CarouselEvent extends StatelessWidget {
  final String name; // nom de l'événement
  final String image; // image de l'événement
  final String date; // date de l'événement
  final int id; // id de l'événement
  final bool isFavorite; // est-ce que l'événement est en favoris
  final Function onTap; // action à faire sur l'item
  final Function onRemoveFavorite; // action à faire pour enlever l'événement des favoris

  const CarouselEvent({
    required this.name,
    required this.image,
    required this.date,
    required this.id,
    required this.isFavorite,
    required this.onTap,
    required this.onRemoveFavorite,
  });

  @override
  Widget build(BuildContext context) {
    // convertir la date en format "jj/mm/aaaa hh:mm"
    final String dateFormat = "${date.substring(8, 10)}/${date.substring(5, 7)}/${date.substring(0, 4)} ${date.substring(11, 13)}h${date.substring(14, 16)}";
    final String cleanImage = image.replaceFirst(RegExp('data:image\\/jpeg;base64,'), ''); // Enlever le début de la chaîne de l'image

    return GestureDetector(
      onTap: () => onTap(),
      child: Container(
        width: 150,
        constraints: const BoxConstraints(minHeight: 150.0), // Taille minimale de l'item
        margin: const EdgeInsets.symmetric(horizontal: 10.0), // Marge de l'item
        child: Stack( // Stack permet de superposer des widgets
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.center, // Alignement du contenu
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8.0),
                  child: Image.memory(
                    base64Decode(cleanImage), // Décoder l'image en base64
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

                const SizedBox(height: 5.0),

                Text(
                  // afficher la date si elle est à venir, "en cours" si elle est en cours et "terminé" si elle est passée
                  DateTime.parse(date).isBefore(DateTime.now()) ? "Terminé" : DateTime.parse(date).isAtSameMomentAs(DateTime.now()) ? "En cours" : dateFormat,
                  textAlign: TextAlign.center,
                  //style: const TextStyle(fontSize: 12.0, color: AppColors.bleuOrleans),
                  //si la date est passée on affiche "terminé" en la couleur rougeEtat, si la date est en cours on affiche "en cours" en la couleur orangeEtat, sinon on affiche la date en bleuOrleans
                  style: TextStyle(
                    fontSize: 12.0,
                    // la couleur de la date dépend de la date
                    color: DateTime.parse(date).isBefore(DateTime.now()) ? AppColors.rougeEtat : DateTime.parse(date).isAtSameMomentAs(DateTime.now()) ? AppColors.orangeEtat : AppColors.bleuOrleans,
                  ),
                ),
              ],
            ),
            if (isFavorite) // Si l'événement est en favoris
              Positioned( // Bouton pour enlever l'événement des favoris
                top: -5,
                right: 20,
                child: IconButton(
                  icon: const Icon(Icons.favorite, color: AppColors.bleuOrleans),
                  onPressed: () { 
                    onRemoveFavorite(id); // Enlever l'événement des favoris
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}
