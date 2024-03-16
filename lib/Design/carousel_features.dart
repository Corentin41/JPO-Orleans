import 'dart:convert';
import 'package:app_jpo_orleans/Design/app_colors.dart';
import 'package:app_jpo_orleans/Models/composanteModel.dart';
import 'package:app_jpo_orleans/utilsFunctions.dart';
import 'package:flutter/material.dart';

class CarouselFeatures extends StatelessWidget { // Constructeur d'item pour le carousel
  final ComposanteModel composante;

  const CarouselFeatures({
    super.key,
    required this.composante,
  });

  @override
  Widget build(BuildContext context) {
    final List<dynamic> listFeatures = composante.features; // les features d'une composante

    // On vérifie si les données sont chargées et ne sont pas null avant d'afficher le carousel
    return listFeatures.isNotEmpty ? Container(
      padding: const EdgeInsets.symmetric(vertical: 5.0),

      child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10.0),
            child: SizedBox( // Conteneur du carousel
              height: 80,
              child: ListView.builder( // Création du carousel
                scrollDirection: Axis.horizontal, // Defilement horizontal
                itemCount: listFeatures.length, // Nombre d'items du carousel
                itemBuilder: (context, index) {
                  // Constructeur des items du carousel
                  return generateCarouselItemFeatures( // Appel de la classe CarouselFeatures
                    listFeatures[index]['type'], // recupere le nom du feature
                    listFeatures[index]['icon'],
                  );
                },
              ),
            ),
          ),
      ) : const Center( // Afficher un cercle de chargement si les données ne sont pas encore chargées
        child: CircularProgressIndicator()
    );
  }


  Widget generateCarouselItemFeatures(String name, String nomIcon) {
    Color color = UtilsFunctions.getColorFromJson(composante.color);

    return GestureDetector( // Detecte les actions sur ses enfants
      child: Container(
        width: 90,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(
              UtilsFunctions.getIconFromName(nomIcon),
              color: color,
            ),
            const SizedBox(height: 10.0),
            Flexible(child: Text( // Titre du Features
                name.length > 30 ? '${name.substring(0, 30)}...' : name, // garde que les 20 premiers caractères du nom du Features
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14.0, color: color),
              ),
            )
          ],
        ),
      ),
    );
  }
}