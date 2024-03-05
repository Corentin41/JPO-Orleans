import 'package:flutter/material.dart';

import 'Design/app_colors.dart';
import 'Design/carousel_composant.dart';
import 'Design/carousel_event.dart';
import 'favorites.dart';

class AccueilScreen extends StatefulWidget { // page d'accueil
  final Map<String, dynamic> jsonData; // Map pour stocker les données du JSON

  const AccueilScreen({super.key, required this.jsonData});

  @override
  _AccueilScreenState createState() => _AccueilScreenState();
}

class _AccueilScreenState extends State<AccueilScreen> {

  // Fonction pour enlever un event des favoris
  void _removeFromFavorite(int id) {
    setState(() { // Lorque l'event est enlevé des favoris, mettre à jour l'affichage
      Favorites.removeFromFavorites(id.toString());
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
          
            // Les enfants qui composent la page d'accueil
            children: <Widget>[
          
              // 1er enfant : Container avec le logo de l'université
              Container(
                height: 140,
                width: double.maxFinite, // Prend toute la largeur de l'écran
                padding: const EdgeInsets.all(8.0),
                margin:
                    const EdgeInsets.only(left: 10.0, right: 10.0, top: 20.0),
                child: Image.asset('assets/images/logo_univ_orleans.png'),
              ),
          
          
              // 2e enfant : Container avec le carousel des favoris
              Container(
                padding: const EdgeInsets.symmetric(vertical: 5.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20.0),
                      child: const Text(
                        'Mes événements favoris',
                        style: TextStyle(fontSize: 20.0, fontWeight: FontWeight.bold, color: AppColors.bleuOrleans),
                      ),
                    ),
          
                    const SizedBox(height: 10.0),
          
                    FutureBuilder<List<String>>(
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
                              height: 200,
                              child: ListView.builder(
                                  
                                  scrollDirection: Axis.horizontal,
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
                                        
                                        return CarouselEvent(
                              
                                          name: eventData['title'],
                                          image: eventData['images'][0], // Récupérer la première image de l'événement
                                          date : eventData['time'][0]['from'], // Récupérer la date de l'événement
                                          id: eventId,
                                          isFavorite: true, // L'événement est en favoris
                                          onTap: () {
                                            // TODO : Gérer l'action lorsque l'utilisateur appuie sur un événement favori
                                            print('Vous avez appuyé sur ${eventData['title']}');
                                          },
                                          onRemoveFavorite: _removeFromFavorite, // Appel de la fonction pour enlever la suppression des favoris
                              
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
                    ),
          
                  ],
                ),
              ),
          
          
              // 3e enfant : le carousel des composants
              // On vérifie si les données sont chargées et ne sont pa null avant d'afficher le carousel
              widget.jsonData['composantes'] != null && widget.jsonData['composantes'].isNotEmpty ? Container(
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
                        height: 150,
                        child: ListView.builder( // Création du carousel
                                
                          scrollDirection: Axis.horizontal, // Defilement horizontal
                          itemCount: widget.jsonData['composantes'].length, // Nombre d'itemps du carousel
                          itemBuilder: (context, index) {
                             // Constructeur des items du carousel
                            return CarouselComposant( // Appel de la classe CarouselComposant
                              name: widget.jsonData['composantes'][index]['shortName'], // recupere le nom du composant directement du Json
                              image: widget.jsonData['composantes'][index]['pictures'][0], // recupere l'image du composant directement du Json
                              onTap: () {
                                // TODO : Modifier pour afficher la page de la composante
                                print('Vous avez appuyé sur ${widget.jsonData['composantes'][index]['shortName']}');
                              },
                            );
                                
                          },
                                
                        ),
                      ),
                    ),
          
                  ],
                ),
              ) : const Center( // Afficher un cercle de chargement si les données ne sont pas encore chargées
                child: CircularProgressIndicator()
              ),
          
          
              // 4e enfant : la SearchBar
              Container(
                height: 50,
                width: double.maxFinite,
                padding: const EdgeInsets.all(8.0),
                margin:
                    const EdgeInsets.only(left: 10.0, right: 10.0, bottom: 20.0),
                child: SearchAnchor(
                  builder: (BuildContext context, SearchController controller) {
                    return SearchBar(
                      hintText: "Rechercher...",
                      controller: controller,
                      padding: const MaterialStatePropertyAll<EdgeInsets>(
                          EdgeInsets.symmetric(horizontal: 16.0)),
                      onTap: () {
                        controller.openView();
                      },
                      onChanged: (_) {
                        controller.openView();
                      },
                      leading: const Icon(Icons.search),
                    );
                  },
                  suggestionsBuilder:
                      (BuildContext context, SearchController controller) {
                    return List<ListTile>.generate(5, (int index) {
                      final String item = 'item $index';
                      return ListTile(
                        title: Text(item),
                        onTap: () {
                          setState(() {
                            controller.closeView(item);
                          });
                        },
                      );
                    });
                  },
                ),
              )
            ],
          ),
        )
      ),
    );
  }
}