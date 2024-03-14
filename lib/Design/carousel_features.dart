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
              height: 130,
              child: ListView.builder( // Création du carousel
                scrollDirection: Axis.horizontal, // Defilement horizontal
                itemCount: listFeatures.length, // Nombre d'items du carousel
                itemBuilder: (context, index) {
                  // Constructeur des items du carousel
                  return generateCarouselItemFeatures( // Appel de la classe CarouselFeatures
                    listFeatures[index]['type'], // recupere le nom du feature
                    // TODO
                    // listFeatures[index]['icon'],
                    composante.pictures[0],
                  );
                },
              ),
            ),
          ),
      ) : const Center( // Afficher un cercle de chargement si les données ne sont pas encore chargées
        child: CircularProgressIndicator()
    );
  }


  Widget generateCarouselItemFeatures(String name, String image) {
    Color color = UtilsFunctions.getColorFromJson(composante.color);

    return GestureDetector( // Detecte les actions sur ses enfants
      child: Container(
        width: 100,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            ClipRRect( // Image du Features
              borderRadius: BorderRadius.circular(8.0),
              child: Image.memory(
                base64Decode(UtilsFunctions.getCleanImage(image)),
                width: 80.0,
                height: 80.0,
                fit: BoxFit.cover,
                color: color,
              ),
            ),
            const SizedBox(height: 10.0),
            Flexible(child: Text( // Titre du Features
                name.length > 30 ? '${name.substring(0, 30)}...' : name, // garde que les 20 premiers caractères du nom du Features
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14.0, fontWeight: FontWeight.bold, color: color),
              ),
            )
          ],
        ),
      ),
    );
  }
}