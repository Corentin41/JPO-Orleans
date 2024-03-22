import 'package:app_jpo_orleans/Composante/composante.dart';
import 'package:app_jpo_orleans/Design/app_colors.dart';
import 'package:app_jpo_orleans/Models/composanteModel.dart';
import 'package:app_jpo_orleans/utilsFunctions.dart';
import 'package:flutter/material.dart';

class CarouselComposant extends StatelessWidget { // Constructeur d'item pour le carousel
  final List<ComposanteModel> composants; // Liste des composants
  final Map<String, dynamic> jsonData; // Map pour stocker les données du JSON

  const CarouselComposant({
    super.key, 
    required this.composants,
    required this.jsonData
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
                    context, // Passer le contexte
                    composants[index], // Passer le composant à afficher
                    jsonData, // Passer les données à afficher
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
  Widget generateCarouselItemComposant(BuildContext context, ComposanteModel composante, Map<String, dynamic> jsonData) { 

    return GestureDetector( // Detecte les actions sur ses enfants
      onTap: () => {
        Navigator.push( // Naviguer vers la page de l'événement
          context,
          MaterialPageRoute(
            builder: (context) => Composante(
              composante: composante,
              jsonData: jsonData,
            ),
          ),
        )
      }, // Action à effectuer lorsqu'on clique sur un composant
      child: Container(
        width: 180,
        constraints: const BoxConstraints(minHeight: 150.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            
            // Afficher les images du composant
            UtilsFunctions.hasImages("composante", composante.pictures, 130, 130, 8),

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