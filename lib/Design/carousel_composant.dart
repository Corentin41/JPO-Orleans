import 'dart:convert';

import 'package:app_jpo_orleans/Design/app_colors.dart';
import 'package:app_jpo_orleans/Models/composanteModel.dart';
import 'package:app_jpo_orleans/utilsFunctions.dart';
import 'package:flutter/material.dart';

class CarouselComposant extends StatelessWidget { // Constructeur d'item pour le carousel
  final List<ComposanteModel> composants; // Liste des composants

  const CarouselComposant({
    super.key, 
    required this.composants,
  });

  @override
  Widget build(BuildContext context) {
    // On vérifie si les données sont chargées et ne sont pa null avant d'afficher le carousel
    return composants.isNotEmpty ? Container(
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
                itemCount: composants.length, // Nombre d'items du carousel
                itemBuilder: (context, index) {

                  // Constructeur des items du carousel
                  return generateCarouselItemComposant( // Appel de la classe CarouselComposant
                    composants[index], // Passer le composant à afficher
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

  // Constructeur d'item pour le carousel
  Widget generateCarouselItemComposant(ComposanteModel composante) { 

    return GestureDetector( // Detecte les actions sur ses enfants
      onTap: () => {}, // Action à effectuer lorsqu'on clique sur un composant
      child: Container(
        width: 180,
        constraints: const BoxConstraints(minHeight: 150.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            ClipRRect( // Image du composant
              borderRadius: BorderRadius.circular(8.0),
              child: Image.memory(
                base64Decode(UtilsFunctions.getCleanImage(composante.pictures[0])),
                width: 130.0,
                height: 130.0,
                fit: BoxFit.cover,
              ),
            ),

            const SizedBox(height: 10.0),
            
            Text( // Titre du composant
              composante.shortName.length > 30 ? '${composante.shortName.substring(0, 30)}...' : composante.shortName, // garde que les 20 premiers caractères du nom du composant
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 14.0, fontWeight: FontWeight.bold, color: AppColors.bleuOrleans),
            ),
          ],
        ),
      ),
    );
  }
}