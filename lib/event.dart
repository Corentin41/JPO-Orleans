import 'package:app_jpo_orleans/Models/composanteModel.dart';
import 'package:app_jpo_orleans/Models/eventModel.dart';
import 'package:flutter/material.dart';
import 'package:app_jpo_orleans/Design/app_colors.dart';
import 'package:app_jpo_orleans/Design/image_slider.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:app_jpo_orleans/utilsFunctions.dart';

// La page de détail de l'événement
class Evenement extends StatefulWidget {

  final EventModel event;
  final ComposanteModel composante;

  const Evenement({super.key, required this.event, required this.composante});

  @override
  // ignore: library_private_types_in_public_api
  _EvenementState createState() => _EvenementState();
}

class _EvenementState extends State<Evenement> {

  @override
  Widget build(BuildContext context) {
    Color color = UtilsFunctions.getColorFromJson(widget.composante.color);

    var markdownData = UtilsFunctions.htmlToMarkdown(widget.event.description);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: color,
            title: Text(
              widget.event.title,
              style: const TextStyle(color: Color.fromARGB(255, 255, 255, 255)),
            ),
        ),
        body: Column(
          children: <Widget>[
            const ImageSliders(
              images: [ // à modifier pour que ça prenne une liste d'images dans l'image_slider.dart
                ExactAssetImage('assets/images/logo_univ_orleans.png'),
                ExactAssetImage('assets/images/image_test.jpg'),
                ExactAssetImage('assets/images/logo_univ_orleans.png'),
            ],
            ),
            TabBar(
              labelColor: color,
              unselectedLabelColor: Colors.grey,
              indicatorColor: color,
              tabs: const [
                Tab(
                  icon: Icon(Icons.info), // Utilisez Icons.info_outline pour une autre variante.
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
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Chip(
                                  label: Text('Type : ${widget.event.type}', style: const TextStyle(color: Colors.white)),
                                  side: BorderSide(color: color),
                                  backgroundColor: color,
                                ),
                                Chip(
                                  label: Text('Le ${UtilsFunctions.formatDate(widget.event.time[0]['from'])}', style: const TextStyle(color: Colors.white)),
                                  side: BorderSide(color: color),
                                  backgroundColor: color,
                                ),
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
                                    color: Colors.black, // ou Theme.of(context).textTheme.bodyText1.color pour utiliser la couleur par défaut du texte
                                  ),
                                  children: <TextSpan>[
                                    const TextSpan(
                                      text: 'Par : ',
                                      style: TextStyle(
                                        color: AppColors.bleuOrleans, // Couleur que vous voulez pour "Par :"
                                      ),
                                    ),
                                    TextSpan(
                                      text: '${widget.event.speaker.join(', ')}.', // Reste du texte
                                      // Aucun style supplémentaire n'est nécessaire si vous voulez le style par défaut défini ci-dessus
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const Divider(height: 20, thickness: 1),
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 8.0),
                              child: Text(
                                'Descriptif',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.bleuOrleans
                                ),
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
                    ) 
                  ),
                  const Center(child: Text('Content of Tab 2')),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}