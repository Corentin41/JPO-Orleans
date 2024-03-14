import 'dart:convert';

import 'package:app_jpo_orleans/Design/app_colors.dart';
import 'package:flutter/material.dart';

class CarouselComposant extends StatelessWidget { // Constructeur d'item pour le carousel
  final Map<String, dynamic> jsonData; // Map pour stocker les données du JSON

  const CarouselComposant({
    super.key, 
    required this.jsonData,
  });

  @override
  Widget build(BuildContext context) {
    // On vérifie si les données sont chargées et ne sont pa null avant d'afficher le carousel
    return jsonData['composantes'] != null && jsonData['composantes'].isNotEmpty ? Container(
      padding: const EdgeInsets.symmetric(vertical: 5.0),
      
      child: Column( // Contient le titre et le carousel
        crossAxisAlignment: CrossAxisAlignment.start, // Aligner les enfants à gauche
        children: [
          Container( // Titre
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: const Text(
              'Composantes',
              style: TextStyle(fontSize: 20.0, fontWeight: FontWeight.bold, color: AppColors.bleuOrleans),
            ),
          ),
      
          const SizedBox(height: 10.0), // Sepateur entre le titre et le carousel
          
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10.0),
            child: SizedBox( // Conteneur du carousel
              height: 180,
              child: ListView.builder( // Création du carousel
                      
                scrollDirection: Axis.horizontal, // Defilement horizontal
                itemCount: jsonData['composantes'].length, // Nombre d'itemps du carousel
                itemBuilder: (context, index) {
                    // Constructeur des items du carousel
                  return generateCarouselItemComposant( // Appel de la classe CarouselComposant
                    jsonData['composantes'][index]['shortName'], // recupere le nom du composant directement du Json
                    jsonData['composantes'][index]['pictures'][0], // recupere l'image du composant directement du Json
                  );
                      
                },
                      
              ),
            ),
          ),

        ],
      ),
    ) : const Center( // Afficher un cercle de chargement si les données ne sont pas encore chargées
      child: CircularProgressIndicator()
    );
  }


  Widget generateCarouselItemComposant(String name, String image) {
    final String cleanImage = image.replaceFirst(RegExp('data:image\\/jpeg;base64,'), ''); // Enlever le début de la chaîne de l'image

    return GestureDetector( // Detecte les actions sur ses enfants
      onTap: () => print('Vous avez appuyé sur $name'),
      child: Container(
        width: 180,
        constraints: const BoxConstraints(minHeight: 150.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            ClipRRect( // Image du composant
              borderRadius: BorderRadius.circular(8.0),
              child: Image.memory(
                base64Decode(cleanImage), // Décoder l'image en base64
                width: 130.0,
                height: 130.0,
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