import 'dart:convert';

import 'package:app_jpo_orleans/Design/app_colors.dart';
import 'package:flutter/material.dart';

class CarouselComposant extends StatelessWidget { // Constructeur d'item pour le carousel
  final String name; // nom du composant
  final String image; // image du composant
  final Function onTap; // action à faire sur l'item

  const CarouselComposant({
    required this.name, 
    required this.image, 
    required this.onTap
  });

  @override
  Widget build(BuildContext context) {
    final String cleanImage = image.replaceFirst(RegExp('data:image\\/jpeg;base64,'), ''); // Enlever le début de la chaîne de l'image

    return GestureDetector( // Detecte les actions sur ses enfants
      onTap: () => onTap(),
      child: Container(
        width: 150,
        constraints: const BoxConstraints(minHeight: 150.0),
        margin: const EdgeInsets.symmetric(horizontal: 10.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            ClipRRect( // Image du composant
              borderRadius: BorderRadius.circular(8.0),
              child: Image.memory(
                base64Decode(cleanImage), // Décoder l'image en base64
                width: 100.0,
                height: 100.0,
                fit: BoxFit.cover,
              ),
            ),

            const SizedBox(height: 10.0),
            
            Text( // Titre du composant
              name.length > 30 ? '${name.substring(0, 30)}...' : name, // garde que les 20 premiers caractères du nom du composant
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 14.0, fontWeight: FontWeight.bold, color: AppColors.bleuOrleans),
            ),
          ],
        ),
      ),
    );
  }
}