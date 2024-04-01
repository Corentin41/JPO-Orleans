import 'package:app_jpo_orleans/Evenement/event.dart';
import 'package:app_jpo_orleans/Models/composanteModel.dart';
import 'package:app_jpo_orleans/Models/eventModel.dart';
import 'package:app_jpo_orleans/Models/favorites_provider.dart';
import 'package:app_jpo_orleans/utilsFunctions.dart';
import 'package:flutter/material.dart';
import 'package:app_jpo_orleans/Design/app_colors.dart';
import 'package:provider/provider.dart';

class CarouselEvent extends StatefulWidget {
  final List<EventModel> events; // Liste des événements
  final bool isFavorite; // Vérifier si l'événement est en favoris
  final Map<String, dynamic> jsonData; // Map pour stocker les données du JSON


  const CarouselEvent({
    super.key, 
    required this.events,
    required this.isFavorite,
    required this.jsonData
  });

  @override
  State<CarouselEvent> createState() => _CarouselEventState();
}

class _CarouselEventState extends State<CarouselEvent> {

  @override
  Widget build(BuildContext context) {
    if (widget.isFavorite) { // Si l'événement est en favoris
      return Consumer<FavoritesProvider>( // Utiliser le provider pour gérer les favoris
        builder: (context, favoritesProvider, _) {
          return carouselEventsWithFavoris(widget.events, widget.jsonData); // Construire le carousel des événements en favoris
        },
      );
    }
    return carouselEvents(widget.events, widget.jsonData);
  }

  // Constructeur du carousel des événements non favoris
  Widget carouselEvents(List<EventModel> events, Map<String, dynamic> jsonData) {
    if (events.isEmpty) {
      return const Padding(
          padding: EdgeInsets.all(20.0),
          child: Text('Aucun événement pour cette composante')
        );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10.0),
      child: SizedBox(
        height: 230,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          itemCount: events.length,
          itemBuilder: (context, index) {
            return generateCarouselItemEvent(events[index], false, jsonData);
          },
        ),
      )
    );
  }

  // Constructeur du carousel des événements en favoris
  Widget carouselEventsWithFavoris(List<EventModel> events, Map<String, dynamic> jsonData){
    return FutureBuilder<List<String>>(
      future: Provider.of<FavoritesProvider>(context).getFavorites(), // Récupérer les favoris depuis SharedPreferences
      builder: (context, snapshot) {
        print("data: ${snapshot.data}");
        print("connectionState: ${snapshot.connectionState}");

        if (snapshot.connectionState == ConnectionState.waiting && snapshot.data == null) {
          // Afficher un cercle de chargement si les favoris sont en cours de chargement
          return const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.0),
            child: CircularProgressIndicator(),
          );
        }

        else if (snapshot.hasError) {
          // Gérer les erreurs possibles
          return const Text('Erreur de chargement des favoris');
        }

        else {

          // Si aucun favori n'est trouvé, l'afficher
          if (snapshot.data == null || snapshot.data!.isEmpty) {
            return const Padding(
              padding: EdgeInsets.all(30.0), 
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
                    if (eventId != null && events.isEmpty == false) {
                    
                      // Récupérer les données de l'événement correspondant à l'ID
                      final EventModel eventData = events.firstWhere((element) => element.id == eventId);
                         
                      // Générer l'item du carousel
                      return generateCarouselItemEvent(eventData, true, jsonData);
              
                    } 
              
                    else {
                      // Si aucune donnée d'événement n'est trouvée, afficher un message approprié
                      return Text('Événement introuvable pour l\'ID: $eventId');
                    }
              
                  },
              
                ),
            ),
          );
        }
      },
    );
  }

  // Constructeur d'item pour le carousel
  Widget generateCarouselItemEvent(EventModel event, bool isFavorite, Map<String, dynamic> jsonData) {

    // Récupérer les données de la composante correspondant à l'événement
    var composanteJson = jsonData['composantes'].firstWhere((composante) => composante['id'] == int.parse(event.composante), orElse: () => null);
    composanteJson ??= jsonData['accueil'].firstWhere((composante) => composante['id'] == int.parse(event.composante), orElse: () => null);
    final composante = ComposanteModel.fromJson(composanteJson);

    return GestureDetector(
      onTap: () => {
        Navigator.push( // Naviguer vers la page de l'événement
          context,
          MaterialPageRoute(
            builder: (context) => Evenement(
              event : event,
              composante: composante,
              jsonData: jsonData,
            ),
          ),
        )
      },
      child: Container(
        width: 180,
        constraints: const BoxConstraints(minHeight: 150.0), // Taille minimale de l'item
        child: Stack( // Stack permet de superposer des widgets
          alignment: AlignmentDirectional.center,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.center, // Alignement du contenu
              children: [
              
                // Afficher les images de l'événement
                UtilsFunctions.hasImages("event", event.images, 130, 130, 8),

                const SizedBox(height: 10.0),

                Text(
                  event.title.length > 30 ? '${event.title.substring(0, 30)}...' : event.title, // garde que les 20 premiers caractères du nom de l'événement
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 14.0, fontWeight: FontWeight.bold, color: AppColors.bleuOrleans),
                ),

                const SizedBox(height: 5.0),

                // Afficher le statut de l'événement
                UtilsFunctions.getEventStatus(event.time, 'center', 12),
                
              ],
            ),

            if (isFavorite) // Si l'événement est en favoris
              Positioned( // Bouton pour enlever l'événement des favoris
                top: -5,
                right: 20,
                child: IconButton(
                    icon: const Icon(Icons.favorite, color: AppColors.bleuOrleans),
                    onPressed: () { 
                      Provider.of<FavoritesProvider>(context, listen: false).removeFromFavorites(event.id.toString()); // Enlever l'événement des favoris

                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          backgroundColor: AppColors.bleuOrleans,
                          content: Text('Événement retiré des favoris',
                            style: TextStyle(color: Colors.white),
                          ),
                          duration: Duration(seconds: 2),
                        ),
                      );

                    },
                  ),
              ),
            
          ],
        ),
      ),
    );
  }

}