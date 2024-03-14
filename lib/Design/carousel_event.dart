import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:app_jpo_orleans/Design/app_colors.dart';
import 'package:app_jpo_orleans/favorites.dart';

class CarouselEvent extends StatefulWidget {
  final Map<String, dynamic> jsonData; // Map pour stocker les données du JSON
  final bool isFavorite; // Vérifier si l'événement est en favoris


  const CarouselEvent({
    super.key, 
    required this.jsonData,
    required this.isFavorite,
  });

  @override
  State<CarouselEvent> createState() => _CarouselEventState();
}

class _CarouselEventState extends State<CarouselEvent> {

  void _removeFromFavorite(int id) {
    setState(() { // Lorque l'event est enlevé des favoris, mettre à jour l'affichage
      Favorites.removeFromFavorites(id.toString());
    });
  }

  @override
  Widget build(BuildContext context){
    return FutureBuilder<List<String>>(
      future: Favorites.getFavorites(), // Récupérer les favoris depuis SharedPreferences
      builder: (context, snapshot) {

        if (snapshot.connectionState == ConnectionState.waiting) {
          // Afficher un cercle de chargement si les favoris sont en cours de chargement
          return const CircularProgressIndicator();
        }

        else if (snapshot.hasError) {
          // Gérer les erreurs possibles
          print('Erreur: ${snapshot.error}');
        }

        else {

          // Si aucun favori n'est trouvé, l'afficher
          if (snapshot.data?.isEmpty ?? true) {
            return const Padding(
              padding: EdgeInsets.all(20.0), 
              child: Text('Aucun événement en favori')
            );
          }

          // Sinon, construire le carousel des favoris en utilisant les ID récupérés
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10.0),
            child: SizedBox(
              height: 230,
              child: ListView.builder(
                  
                  scrollDirection: Axis.horizontal, // Faire défiler horizontalement
                  itemCount: snapshot.data!.length,
                  itemBuilder: (context, index) {
            
                    // Trouver l'événement correspondant à l'ID dans jsonData
                    // Il faut convertir l'ID en int
                    final eventId = int.tryParse(snapshot.data?[index] ?? '');
              
                    // Verifier si l'ID est valide et si l'événement existe dans les données
                    if (eventId != null && widget.jsonData['evenements'] != null) {
                    
                      // Récupérer les données de l'événement correspondant à l'ID
                      final eventData = widget.jsonData['evenements'].firstWhere((event) => event['id'] == eventId, orElse: () => null);
                      
                      if (eventData != null) {
                        
                        return generateCarouselItemEvent( // Générer l'item du carousel
              
                          eventData['title'], // Récupérer le titre de l'événement
                          eventData['images'][0], // Récupérer la première image de l'événement
                          eventData['time'][0]['from'], // Récupérer la date de l'événement
                          eventId, // Récupérer l'ID de l'événement
                          widget.isFavorite, // Vérifier si l'événement est en favoris  
                        );
              
                      }
              
                    } 
              
                    else {
                      // Si aucune donnée d'événement n'est trouvée, afficher un message approprié
                      return Text('Événement introuvable pour l\'ID: $eventId');
                    }
              
                    return const SizedBox.shrink(); // Retourner un widget vide si aucune donnée n'est trouvée
                  },
              
                ),
            ),
          );
        }
        return const SizedBox.shrink(); // Retourner un widget vide si aucune donnée n'est trouvée
      },
    );
  }

  // Genere les items du carousel
  Widget generateCarouselItemEvent(String name, String image, String date, int id, bool isFavorite) {
    // convertir la date en format "jj/mm/aaaa hh:mm"
    final String dateFormat = "${date.substring(8, 10)}/${date.substring(5, 7)}/${date.substring(0, 4)} ${date.substring(11, 13)}h${date.substring(14, 16)}";
    final String cleanImage = image.replaceFirst(RegExp('data:image\\/jpeg;base64,'), ''); // Enlever le début de la chaîne de l'image

    return GestureDetector(
      onTap: () => print('Vous avez appuyé sur $name'),
      child: Container(
        width: 180,
        constraints: const BoxConstraints(minHeight: 150.0), // Taille minimale de l'item
        child: Stack( // Stack permet de superposer des widgets
          alignment: AlignmentDirectional.center,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.center, // Alignement du contenu
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8.0),
                  child: Image.memory(
                    base64Decode(cleanImage), // Décoder l'image en base64
                    width: 130.0,
                    height: 130.0,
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
                top: 0,
                right: 30,
                child: IconButton(
                  icon: const Icon(Icons.favorite, color: AppColors.bleuOrleans),
                  onPressed: () { 
                    _removeFromFavorite(id); // Enlever l'événement des favoris
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

}