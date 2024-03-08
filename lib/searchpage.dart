import 'dart:convert';
import 'package:app_jpo_orleans/Models/composante.dart';
import 'package:app_jpo_orleans/Models/event.dart';
import 'package:flutter/material.dart';
import 'package:app_jpo_orleans/event.dart';

class searchpage extends StatefulWidget {
  final Map<String, dynamic> jsonData; // Map pour stocker les données du JSON

  const searchpage({super.key, required this.jsonData});

  @override
  State<searchpage> createState() => _searchpageState();
}

class _searchpageState extends State<searchpage> {
  List<Map<String, dynamic>> _allComposantes = [];
  List<Map<String, dynamic>> _allEvents = [];
  List<Map<String, dynamic>> _newlist = [];


  // Rechercher en fonction du nom d'évènement
  void _searchlist(String value) {

    // Récupérer toutes les infos d'une composante
    for (var i = 0; i < widget.jsonData['composantes'].length; i++) {
      //print('composantes : ${widget.jsonData['composantes'][i]["id"]}');
      _allComposantes.add({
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
        "imageType": "composante",
        "isFavorite": false
        // A supprimer (une composante ne peut pas être en favs!!!!)
      });
    }

    // Récupérer toutes les infos d'un évènement
    for (var i = 0; i < widget.jsonData['evenements'].length; i++) {
      _allEvents.add({
        "type": widget.jsonData['evenements'][i]["type"],
        "description": widget.jsonData['evenements'][i]["description"],
        "id": widget.jsonData['evenements'][i]["id"],
        "composanteID": widget.jsonData['evenements'][i]["composante"],
        "title": widget.jsonData['evenements'][i]["title"],
        "time": widget.jsonData['evenements'][i]["time"],
        "images": widget.jsonData['evenements'][i]["images"],
        "tags": widget.jsonData['evenements'][i]["tags"],
        "speaker": widget.jsonData['evenements'][i]["speaker"],
        "imageType": "event",
        "isFavorite": false // Par défaut, on ne possède aucun favoris
      });
    }

    setState(() {
      // Code pour les composantes
      /*if (value.isEmpty) {
        _newlist = _allComposantes;
      } else {
        _newlist = _allComposantes
            .where((element) => element['fullName']
            .toString()
            .toLowerCase()
            .contains(value.toString().toLowerCase()))
            .toList();
      }*/

      // Code pour les évènements
      if (value.isEmpty) {
        _newlist = _allEvents;
      } else {
        _newlist = _allEvents
            .where((element) =>
            element['title']
                .toString()
                .toLowerCase()
                .contains(value.toString().toLowerCase()))
            .toList();
      }
    });
  }


  // Modifie la forme de l'image selon le type de résultat
  // - image ronde pour une composante
  // - image carrée avec bords arrondis pour un évent
  avatarDisplay(String imageType) {
    if (imageType == 'composante') {
      return ClipRRect(
        borderRadius: BorderRadius.circular(8.0),
        child: Image.asset('assets/images/image_test.jpg'),
      );
    }
    else {
      return const CircleAvatar(
          backgroundImage: AssetImage('assets/images/image_test.jpg',
          ));
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Search Page"),
      ),

      body: Column(

        children: [

          // 1er enfant : la SearchBar
          Container(
            height: 80,
            width: double.maxFinite,
            padding: const EdgeInsets.all(10),
            child: SearchBar(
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
                itemCount: _newlist.length,
                itemBuilder: (context, index) {

                  // Récupérer le type d'image (composante ou évènement)
                  final String imageType = _newlist[index]['imageType'];

                  return GestureDetector(
                    onTap: () {
                      final eventData = widget.jsonData['evenements'][index];
                      final Event event = Event.fromJson(eventData);
                      var composanteJson = widget.jsonData['composantes'].firstWhere((composante) => composante['id'] == int.parse(event.composante), orElse: () => null);
                      composanteJson ??= widget.jsonData['accueil'].firstWhere((composante) => composante['id'] == int.parse(event.composante), orElse: () => null);
                      final composante = Composante.fromJson(composanteJson);

                      Navigator.push(
                        context,

                        // Pour une composante
                        /*MaterialPageRoute(
                          builder: (context) => composante(
                            context,
                            _newlist[index]['id'],
                            _newlist[index]['campus'],
                            _newlist[index]['shortName'],
                            _newlist[index]['fullName'],
                            _newlist[index]['greeting'],
                            _newlist[index]['description'],
                            _newlist[index]['tags'],
                            _newlist[index]['color'],
                            _newlist[index]['pictures'],
                            _newlist[index]['heroHeading'],
                            _newlist[index]['slogans'],
                            _newlist[index]['features'],
                          ),
                        ),*/

                        // Pour un évènement
                        MaterialPageRoute(
                          builder: (context) => Evenement(
                            event : event,
                            composante: composante,
                          ),
                        )
                      );
                    },
                    child: Card(
                      child: ListTile(
                        // Appel à la fonction avatarDisplay()
                        // - afficher image ronde si le résultat est un évènement
                        // - afficher une image carrée si le résultat est une composante
                        leading: avatarDisplay(imageType),
                        title: Text(_newlist[index]['title'],
                          //title: Text(_newlist[index]['fullName'],
                          // Tronquer le titre s'il est trop long
                          overflow: TextOverflow.ellipsis,),
                        subtitle: const Text('En cours',
                          style: TextStyle(color: Colors.orange),),
                        trailing: IconButton(
                          icon:
                          _newlist[index]['isFavorite']
                          // Si isFavorite est à true alors afficher un coeur plein
                              ? Icon(Icons.favorite, color: Colors.blueAccent)
                          // Sinon afficher un coeur vide
                              : Icon(Icons.favorite_border, color: Colors.blueAccent),
                          onPressed: () {
                            setState(() {
                              // Quand on clique sur l'icone favoris on change la valeur du booléen isFavorite
                              _newlist[index]['isFavorite'] = !_newlist[index]['isFavorite'];
                            });
                          },
                        ),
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