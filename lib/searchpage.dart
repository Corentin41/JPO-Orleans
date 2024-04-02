import 'package:app_jpo_orleans/Design/app_colors.dart';
import 'package:app_jpo_orleans/Models/composanteModel.dart';
import 'package:app_jpo_orleans/Models/eventModel.dart';
import 'package:app_jpo_orleans/Models/favorites_provider.dart';
import 'package:app_jpo_orleans/utilsFunctions.dart';
import 'package:flutter/material.dart';
import 'package:app_jpo_orleans/Evenement/event.dart';
import 'package:provider/provider.dart';
import 'Composante/composante.dart';

class Searchpage extends StatefulWidget {
  final Map<String, dynamic> jsonData; // Map pour stocker les données du JSON

  final String eventString = 'event';
  final String composanteString = 'composante';

  const Searchpage({super.key, required this.jsonData});

  @override
  State<Searchpage> createState() => _SearchpageState();
}

class _SearchpageState extends State<Searchpage> {

  // Déclarations des listes qui vont contenir les composantes et évènements
  Set<Map<String, dynamic>> _allComposantes = {};
  Set<Map<String, dynamic>> _allEvents = {};

  // Déclaration de la liste qui va contenir tous les résultats de la recherche
  dynamic _searchTerms = {};

  // Rechercher en fonction du nom d'évènement
  void _searchlist(String value) {

    // Remettre à zéro les listes de résultats
    _searchTerms = {};
    _allComposantes = {};
    _allEvents = {};

    // Mettre à jour _searchTerms à chaque fois que la valeur dans la SearchBar change
    setState(() {
      // Afficher les résultats qui matchent avec nos évènements et nos composantes
      if (value.isNotEmpty) {
        // Récupérer toutes les infos d'une composante
        for (var i = 0; i < widget.jsonData['composantes'].length; i++) {
          _allComposantes.add({
            "elementType": widget.composanteString,
            "id": widget.jsonData['composantes'][i]["id"],
            "campus": widget.jsonData['composantes'][i]["campus"],
            "shortName": widget.jsonData['composantes'][i]["shortName"],
            "fullName": widget.jsonData['composantes'][i]["fullName"],
            "greeting": widget.jsonData['composantes'][i]["greeting"],
            "description": widget.jsonData['composantes'][i]["description"],
            "tags": widget.jsonData['composantes'][i]["tags"],
            "color": widget.jsonData['composantes'][i]["color"],
            "pictures": widget.jsonData['composantes'][i]["pictures"],
            "heroHeading": widget.jsonData['composantes'][i]["heroHeading"],
            "slogans": widget.jsonData['composantes'][i]["slogans"],
            "features": widget.jsonData['composantes'][i]["features"],
          });
        }

        // Récupérer toutes les infos d'un évènement
        for (var i = 0; i < widget.jsonData['evenements'].length; i++) {
          _allEvents.add({
            "elementType": widget.eventString,
            "type": widget.jsonData['evenements'][i]["type"],
            "description": widget.jsonData['evenements'][i]["description"],
            "id": widget.jsonData['evenements'][i]["id"],
            "where": widget.jsonData['evenements'][i]['where'],
            "composante": widget.jsonData['evenements'][i]["composante"],
            "title": widget.jsonData['evenements'][i]["title"],
            "time": widget.jsonData['evenements'][i]["time"],
            "images": widget.jsonData['evenements'][i]["images"],
            "tags": widget.jsonData['evenements'][i]["tags"],
            "speaker": widget.jsonData['evenements'][i]["speaker"],
          });
        }

        // Remplir à nouveau la liste avec les résultats qui matchent (pour les composantes)
        _searchTerms = _allComposantes
            .where((element) => element['fullName']
            .toString()
            .toLowerCase()
            .contains(value.toString().toLowerCase()))
            .toSet();

        _searchTerms.addAll(_allComposantes
            .where((element) => element['shortName']
            .toString()
            .toLowerCase()
            .contains(value.toString().toLowerCase())).toSet());

        _searchTerms.addAll(_allComposantes
            .where((element) => element['tags']
            .toString()
            .toLowerCase()
            .contains(value.toString().toLowerCase())).toSet());

        // Remplir à nouveau la liste avec les résultats qui matchent (pour les évènements)
        _searchTerms.addAll(_allEvents
            .where((element) => element['title']
            .toString()
            .toLowerCase()
            .contains(value.toString().toLowerCase())).toSet());

        _searchTerms.addAll(_allEvents
            .where((element) => element['tags']
            .toString()
            .toLowerCase()
            .contains(value.toString().toLowerCase())).toSet());

        // Pour finir on transforme _searchTerms en une liste
        _searchTerms = _searchTerms.toList();

      }

    });

  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Rechercher",
          style: TextStyle(color: AppColors.bleuOrleans),
        ),
        iconTheme: const IconThemeData(color: AppColors.bleuOrleans),
      ),

      body: Column(

        children: [

          // 1er enfant : la SearchBar
          Container(
            height: 80,
            width: double.maxFinite,
            padding: const EdgeInsets.all(10),
            child: SearchBar(
              autoFocus: true,
              leading: const Icon(Icons.search),
              hintText: 'Rechercher',

              // Déclenche la fonction de recherche _searchlist() à chaque modification de recherche
              onChanged: (value) {
                _searchlist(value);
              },
            ),
          ),


          // 2e enfant : les résultats de la recherche
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(5),
              child: ListView.builder(
                itemCount: _searchTerms.length,
                itemBuilder: (context, index) {

                  // Récupérer le type d'image (composante ou évènement)
                  final String elementType = _searchTerms[index]['elementType'];

                  // Rediriger vers la page qui détaille les infos de l'élément
                  return GestureDetector(
                    onTap: () {
                      // Si l'élément est un évènement alors rediriger vers la page Evenement
                      if (elementType.compareTo(widget.eventString) == 0) {
                        final eventData = _searchTerms[index];
                        final EventModel event = EventModel.fromJson(eventData);

                        var composanteJson = widget.jsonData['composantes'].firstWhere((composante) => composante['id'] == int.parse(event.composante), orElse: () => null);
                        composanteJson ??= widget.jsonData['accueil'].firstWhere((composante) => composante['id'] == int.parse(event.composante), orElse: () => null);
                        final composante = ComposanteModel.fromJson(composanteJson);

                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => Evenement(
                              event : event,
                              composante: composante,
                              jsonData: widget.jsonData,
                            ),
                          ),
                        );
                      }

                      // Sinon rediriger vers la page Composante
                      else {
                        final composanteData = _searchTerms[index];
                        final ComposanteModel composante = ComposanteModel.fromJson(composanteData);

                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => Composante(
                              composante: composante,
                              jsonData: widget.jsonData,
                            ),
                          ),
                        );
                      }
                    },



                    // Affiche les résultats de la recherche sous forme de liste
                    child: Card(

                      child: Consumer<FavoritesProvider>( // Utiliser Consumer pour écouter les changements dans FavoritesProvider
                        builder: (context, favoritesProvider, _) {
                      
                      
                      return ListTile(

                        // Gestion de l'affichage de l'avatar
                        leading: elementType.compareTo(widget.eventString) == 0
                          // Vérifier si un évènement possède au moins une image
                          ? _searchTerms[index]['images'].length == 0
                            // S'il n'y a pas d'image alors afficher une image par défaut (default_event.jpg)
                            ? UtilsFunctions.hasImages(elementType, [], 50, 50, 100)
                            // Sinon utiliser la première image disponible de cet évènement
                            : UtilsFunctions.hasImages(elementType,  _searchTerms[index]['images'], 50, 50, 100)
                          // Vérifier si une composante possède au moins une image
                          : _searchTerms[index]['pictures'].length == 0
                            // S'il n'y a pas d'image alors afficher une image par défaut (default_component.jpg)
                            ? UtilsFunctions.hasImages(elementType, [], 50, 50, 100)
                            // Sinon utiliser la première image disponible de cette composante
                            : UtilsFunctions.hasImages(elementType, _searchTerms[index]['pictures'], 50, 50, 100),


                        // Gestion de l'affichage du titre
                        title: elementType.compareTo(widget.eventString) == 0
                            // Si l'élémént est un évènement
                            ? Text(_searchTerms[index]['title'],
                          overflow: TextOverflow.ellipsis,)
                            // Si l'élémént est une composante
                            : Text(_searchTerms[index]['fullName'],
                          overflow: TextOverflow.ellipsis,),


                        // Gestion de l'affichage de l'état de l'évènement
                        subtitle: elementType.compareTo(widget.eventString) == 0
                            // Si l'élément est un évènement alors on affiche la date en sous-titre
                            ? UtilsFunctions.getEventStatus(_searchTerms[index]['time'], 'center', 10)
                            // Sinon on n'affiche rien
                            : const Text(''),


                        // Si un élément est de type évènement alors on offre la possibilité de l'ajouter en favoris
                        trailing: elementType.compareTo(widget.eventString) == 0 ? IconButton(
                          icon: FutureBuilder<bool>(
                            future: Future.value(favoritesProvider.isFavorite(_searchTerms[index]['id'].toString())),
                            builder: (context, snapshot) {
                              // Afficher un loader le temps de récupérer les favoris
                              if (snapshot.connectionState == ConnectionState.waiting) {
                                return const CircularProgressIndicator();
                              }
                              else {
                                // Afficher un coeur plein si l'évènement est déjà en favoris
                                return Icon(
                                  snapshot.data == true ? Icons.favorite : Icons.favorite_border,
                                  color: AppColors.bleuOrleans,
                                );
                              }
                            },
                          ),
                          // Ajouter ou retirer un favoris au click sur l'icône
                          onPressed: () {
                            setState(() {
                              Future.value(favoritesProvider.isFavorite(_searchTerms[index]['id'].toString())).then((value) {
                                // Si l'évènement est déjà dans les favoris alors on le retire
                                if (value == true) {
                                  favoritesProvider.removeFromFavorites(_searchTerms[index]['id'].toString());

                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      backgroundColor: AppColors.bleuOrleans,
                                      content: Text('Événement retiré des favoris',
                                        style: TextStyle(color: Colors.white),
                                      ),
                                      duration: Duration(seconds: 2),
                                    ),
                                  );
                                }
                                // Sinon on l'ajoute dans notre liste de favoris
                                else {
                                  favoritesProvider.addToFavorites(_searchTerms[index]['id'].toString());

                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      backgroundColor: AppColors.bleuOrleans,
                                      content: Text('Événement ajouté aux favoris',
                                        style: TextStyle(color: Colors.white),
                                      ),
                                      duration: Duration(seconds: 2),
                                    ),
                                  );

                                }
                              });
                            });
                          }
                        )
                        // Si l'élément n'est pas un évènement alors on n'affiche pas d'icône favoris
                            : null,
                      );
                      },
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}