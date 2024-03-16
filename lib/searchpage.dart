import 'dart:convert';
import 'package:app_jpo_orleans/Models/composanteModel.dart';
import 'package:app_jpo_orleans/Models/eventModel.dart';
import 'package:app_jpo_orleans/utilsFunctions.dart';
import 'package:flutter/material.dart';
import 'package:app_jpo_orleans/event.dart';
import 'composante.dart';

class searchpage extends StatefulWidget {
  final Map<String, dynamic> jsonData; // Map pour stocker les données du JSON

  final String eventString = 'event';
  final String composanteString = 'composante';

  const searchpage({super.key, required this.jsonData});

  @override
  State<searchpage> createState() => _searchpageState();
}

class _searchpageState extends State<searchpage> {
  List<Map<String, dynamic>> _allComposantes = [];
  List<Map<String, dynamic>> _allEvents = [];
  List<Map<String, dynamic>> _searchTerms = [];


  // Rechercher en fonction du nom d'évènement
  void _searchlist(String value) {

    // Remettre à zéro les listes de résultats
    _searchTerms = [];
    _allComposantes = [];
    _allEvents = [];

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
            "isFavorite": false, // Par défaut, on ne possède aucun favoris
            "type": widget.jsonData['evenements'][i]["type"],
            "description": widget.jsonData['evenements'][i]["description"],
            "id": widget.jsonData['evenements'][i]["id"],
            "composanteID": widget.jsonData['evenements'][i]["composante"],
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
            .toList();

        _searchTerms = _allComposantes
            .where((element) => element['shortName']
            .toString()
            .toLowerCase()
            .contains(value.toString().toLowerCase()))
            .toList();

        _searchTerms = _allComposantes
            .where((element) => element['tags']
            .toString()
            .toLowerCase()
            .contains(value.toString().toLowerCase()))
            .toList();

        // Remplir à nouveau la liste avec les résultats qui matchent (pour les évènements)
        _searchTerms += _allEvents
            .where((element) => element['title']
            .toString()
            .toLowerCase()
            .contains(value.toString().toLowerCase()))
            .toList();

        _searchTerms += _allEvents
            .where((element) => element['tags']
            .toString()
            .toLowerCase()
            .contains(value.toString().toLowerCase()))
            .toList();
      }

    });

  }


  // Modifie la forme de l'image selon le type de résultat
  avatarDisplay(String elementType, String image) {

    // Pour les évènements qui n'ont pas d'images
    if (image == 'assets/images/logo_univ_orleans.png/') {
      return ClipRRect(
        borderRadius: BorderRadius.circular(100.0),
        child: Image.asset(
          'assets/images/logo_univ_orleans.png',
          width: 50.0,
          height: 50.0,
          fit: BoxFit.cover,
        ),
      );
    }

    // Si l'élément est une composante alors on retourne une image carrée avec bords arrondis
    if (elementType == 'composante') {
      return ClipRRect(
        borderRadius: BorderRadius.circular(8.0),
        child: Image.memory(
          base64Decode(UtilsFunctions.getCleanImage(image)), // Décoder l'image en base64
          width: 50.0,
          height: 50.0,
          fit: BoxFit.cover,
        ),
      );
    }
    // Sinon on retourne une image ronde
    else {
      return ClipRRect(
        borderRadius: BorderRadius.circular(100.0),
        child: Image.memory(
          base64Decode(UtilsFunctions.getCleanImage(image)), // Décoder l'image en base64
          width: 50.0,
          height: 50.0,
          fit: BoxFit.cover,
        ),
      );
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Rechercher"),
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
              leading: Icon(Icons.search),
              hintText: 'Rechercher',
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
                            ),
                          ),
                        );
                      }
                    },



                    // Affiche les résultats de la recherche
                    child: Card(
                      child: ListTile(
                        // On adapte la forme de l'image selon le type d'élément
                        leading: elementType.compareTo(widget.eventString) == 0
                          // S'il n'y a pas d'image pour cet évènement alors afficher logo université
                          ? _searchTerms[index]['images'].length == 0
                            ? avatarDisplay(elementType, 'assets/images/logo_univ_orleans.png/')
                            : avatarDisplay(elementType, _searchTerms[index]['images'][0])
                          // Si c'est une composante alors on affiche une image carrée
                          : avatarDisplay(elementType, _searchTerms[index]['pictures'][0]),

                        // On adapte le titre selon le type d'élément
                        title: elementType.compareTo(widget.eventString) == 0
                            ? Text(_searchTerms[index]['title'],
                          overflow: TextOverflow.ellipsis,)
                            : Text(_searchTerms[index]['fullName'],
                          overflow: TextOverflow.ellipsis,),

                        // Si l'élément est un évènement alors on affiche la date en sous-titre
                        subtitle: elementType.compareTo(widget.eventString) == 0
                            ? const Text('En cours',
                          style: TextStyle(color: Colors.orange),)
                        // Sinon on affiche autre chose...
                            : Text(_searchTerms[index]['shortName']),

                        // Si l'élément est un évènement alors on peut l'ajouter en favoris
                        trailing: elementType.compareTo(widget.eventString) == 0 ? IconButton(
                          icon: _searchTerms[index]['isFavorite']
                          // Si isFavorite est à true alors afficher un coeur plein
                              ? Icon(Icons.favorite, color: Colors.blueAccent)
                          // Sinon afficher un coeur vide
                              : Icon(Icons.favorite_border, color: Colors.blueAccent),
                          onPressed: () {
                            setState(() {
                              // Quand on clique sur l'icone favoris on change la valeur du booléen isFavorite
                              _searchTerms[index]['isFavorite'] = !_searchTerms[index]['isFavorite'];
                            });
                          },
                        )
                        // Sinon on affiche pas l'icône
                        : null,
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