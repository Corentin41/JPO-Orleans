import 'dart:convert';
import 'dart:async';

import 'package:app_jpo_orleans/Models/composanteModel.dart';
import 'package:app_jpo_orleans/Models/eventModel.dart';
import 'package:app_jpo_orleans/Models/favorites_provider.dart';
import 'package:flutter/material.dart';
import 'package:app_jpo_orleans/Design/image_slider.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:app_jpo_orleans/utilsFunctions.dart';
import 'package:app_jpo_orleans/Evenement/eventMap.dart';
import 'package:provider/provider.dart';

// La page de détail de l'événement
class Evenement extends StatefulWidget {
  final EventModel event;
  final ComposanteModel composante;
  final Map<String, dynamic> jsonData;

  const Evenement(
      {super.key,
      required this.event,
      required this.composante,
      required this.jsonData});

  @override
  // ignore: library_private_types_in_public_api
  _EvenementState createState() => _EvenementState();
}

class _EvenementState extends State<Evenement> {
  @override
  Widget build(BuildContext context) {
    Color color = UtilsFunctions.getColorFromJson(widget.composante.color);

    var markdownData = UtilsFunctions.htmlToMarkdown(widget.event.description);

    final List<Map<String, dynamic>> eventDates = widget.event.time
        .map((e) => {'from': e['from'], 'to': e['to']})
        .toList();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: color,
          title: Text(
            widget.event.title,
            style: const TextStyle(color: Colors.white),
          ),
          iconTheme: const IconThemeData(color: Colors.white),
          actions: [
            Consumer<FavoritesProvider>( // Utiliser le provider pour gérer l'état de l'event en favoris
              builder: (context, favoritesProvider, _) {
                return IconButton(
                  onPressed: () {
                    // Recupérer l'état de l'event en favoris
                    final isFavorite = favoritesProvider.isFavorite(widget.event.id.toString());
                    if (isFavorite) {
                      favoritesProvider.removeFromFavorites(widget.event.id.toString())
                          .then((_) {
                        showDialog(
                          context: context,
                          builder: (BuildContext context) {
                            return AlertDialog(
                              title: const Text('Information'),
                              content: const Text(
                                'L\'événement a été retiré de vos favoris',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                    fontSize:
                                        16), // Modifier la taille de la police
                              ),
                              actions: [
                                Center(
                                  child: TextButton(
                                    onPressed: () {
                                      Navigator.of(context).pop();
                                    },
                                    child: const Text('OK'),
                                  ),
                                ),
                              ],
                            );
                          },
                        );
                      });
                    } else {
                      favoritesProvider.addToFavorites(widget.event.id.toString())
                          .then((_) {
                        showDialog(
                          context: context,
                          builder: (BuildContext context) {
                            return AlertDialog(
                              title: const Text('Information'),
                              content: const Text(
                                'L\'événement a été ajouté à vos favoris',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                    fontSize:
                                        16), // Modifier la taille de la police
                              ),
                              actions: [
                                Center(
                                  child: TextButton(
                                    onPressed: () {
                                      Navigator.of(context).pop();
                                    },
                                    child: const Text('OK'),
                                  ),
                                ),
                              ],
                            );
                          },
                        );
                      });
                    }
                  },
                  icon: FutureBuilder<bool>(
                    future: Future.value(favoritesProvider.isFavorite(widget.event.id.toString())),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting && (snapshot.data != false || snapshot.data != true)) {
                        // Afficher un indicateur de chargement pendant que le Future est en attente
                        return const CircularProgressIndicator();
                      } else {
                        // Utiliser l'icône appropriée en fonction de la valeur résolue du Future
                        return Icon(
                          snapshot.data == true
                              ? Icons.favorite
                              : Icons.favorite_border,
                          color: Colors.white,
                        );
                      }
                    },
                  ),
                );
              },
            ),
          ],
        ),
        body: Column(
          children: <Widget>[
            ImageSliders(
              images: [
                if (widget.event.images.isNotEmpty)
                  for (dynamic img in widget.event.images)
                    Image.memory(
                      base64Decode(UtilsFunctions.getCleanImage(img)),
                      fit: BoxFit.cover,
                    )
                else
                  const ExactAssetImage('assets/images/default_event.jpg')
              ],
            ),
            TabBar(
              labelColor: color,
              unselectedLabelColor: Colors.grey,
              indicatorColor: color,
              tabs: const [
                Tab(
                  icon: Icon(Icons
                      .info), // Utilisez Icons.info_outline pour une autre variante.
                  text: 'Informations',
                ),
                Tab(
                  icon: Icon(Icons.directions), // Icône représentant un trajet.
                  text: 'S\'y rendre',
                ),
              ],
            ),
            Expanded(
              child: TabBarView(
                children: [
                  Center(
                      child: Card(
                    margin: const EdgeInsets.all(8.0),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Column(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Chip(
                                    label: Text('Type : ${widget.event.type}',
                                        style: const TextStyle(
                                            color: Colors.white)),
                                    side: BorderSide(color: color),
                                    backgroundColor: color,
                                  ),
                                ],
                              ),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Chip(
                                    label: Text(
                                        'Le ${UtilsFunctions.formatDate(widget.event.time[0]['from'], widget.event.time[0]['to'])}',
                                        style: const TextStyle(
                                            color: Colors.white)),
                                    side: BorderSide(color: color),
                                    backgroundColor: color,
                                  ),
                                  FloatingActionButton(
                                    onPressed: () {
                                      showDialog(
                                        context: context,
                                        builder: (BuildContext context) {
                                          return AlertDialog(
                                            title:
                                                const Text('Toutes les dates'),
                                            content:
                                                widget.event.time.isNotEmpty
                                                    ? Column(
                                                        mainAxisSize:
                                                            MainAxisSize.min,
                                                        children: [
                                                          for (var date
                                                              in eventDates)
                                                            ListTile(
                                                              title: Text(
                                                                'Le ${UtilsFunctions.formatDate(date['from']!, date['to']!)}',
                                                                style: TextStyle(
                                                                    color: UtilsFunctions.getStatusColor(
                                                                        date[
                                                                            'from']!,
                                                                        date[
                                                                            'to']!)),
                                                              ),
                                                            ),
                                                        ],
                                                      )
                                                    : const Text('Aucune date'),
                                            actions: [
                                              TextButton(
                                                onPressed: () {
                                                  Navigator.of(context).pop();
                                                },
                                                child: const Text('Fermer'),
                                              ),
                                            ],
                                          );
                                        },
                                      );
                                    },
                                    backgroundColor: color,
                                    mini: true,
                                    child: const Icon(Icons.event_note,
                                        color: Colors.white),
                                  )
                                ],
                              )
                            ],
                          ),
                          const Divider(height: 20, thickness: 1),
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8.0),
                            child: RichText(
                              text: TextSpan(
                                style: const TextStyle(
                                  // Définir la couleur par défaut et le style pour tout le texte
                                  fontWeight: FontWeight.bold,
                                  color: Colors
                                      .black, // ou Theme.of(context).textTheme.bodyText1.color pour utiliser la couleur par défaut du texte
                                ),
                                children: <TextSpan>[
                                  TextSpan(
                                    text: 'Par : ',
                                    style: TextStyle(
                                      color: color,
                                    ),
                                  ),
                                  TextSpan(
                                    text:
                                        '${widget.event.speaker.join(', ')}.', // Reste du texte
                                    // Aucun style supplémentaire n'est nécessaire si vous voulez le style par défaut défini ci-dessus
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const Divider(height: 20, thickness: 1),
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8.0),
                            child: Text(
                              'Descriptif',
                              style: TextStyle(
                                  fontWeight: FontWeight.bold, color: color),
                            ),
                          ),
                          Expanded(
                            child: Markdown(
                              data: markdownData,
                            ),
                          )
                        ],
                      ),
                    ),
                  )),
                  EventMap(
                      composante: widget.composante,
                      event: widget.event,
                      jsonData: widget.jsonData),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
