
import 'dart:convert';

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
  final List<String> imageList = [
    'https://via.placeholder.com/400x200',
    'https://via.placeholder.com/400x200',
    'https://via.placeholder.com/400x200',
  ];

  

  String formatDate(String dateStr) {
    // Parse the date string into a DateTime object.
    DateTime dateTime = DateTime.parse(dateStr);
    // Extract the parts of the DateTime object.
    String month = dateTime.month.toString().padLeft(2, '0');
    String day = dateTime.day.toString().padLeft(2, '0');
    String hour = dateTime.hour.toString().padLeft(2, '0');
    String minute = dateTime.minute.toString().padLeft(2, '0');
    // Construct the new date format.
    String newFormat = "$day/$month à $hour h$minute";
    return newFormat;
  }


  // Decode images from base64 to Image 
  List<Image> decodeImages(List<dynamic> images) {
    List<Image> decodedImages = [];
    for (var image in images) {
      imageList.add(base64Decode(UtilsFunctions.getCleanImage(image)) as String);
    }
    return decodedImages;
  }
 
  String removeHtmlTags(String htmlString) {
    final RegExp tagRegEx = RegExp(r'<[^>]*>');
    final String parsedString = htmlString.replaceAll(tagRegEx, '');
    return parsedString.replaceAll('&nbsp;', ' ').replaceAll('&rsquo;', '\'').replaceAll('\u00e9', 'é').replaceAll('\u2019', '\'').replaceAll('\u00e0', 'à');
  } 

  String htmlToMarkdown(String html) {
    String markdown = html;

    // Conversion de <p>...</p>
    final pTagRegExp = RegExp(r'<p>(.*?)<\/p>', multiLine: true, dotAll: true);
    markdown = markdown.replaceAllMapped(pTagRegExp, (Match match) => '${match.group(1)}\n');

    // Conversion de <li>...</li> en Markdown
    final liTagRegExp = RegExp(r'<li>(.*?)<\/li>', multiLine: true, dotAll: true);
    markdown = markdown.replaceAllMapped(liTagRegExp, (Match match) => '* ${match.group(1)}\n');

    // Suppression des balises <ul> et </ul>
    markdown = markdown.replaceAll('<ul>', '').replaceAll('</ul>', '');

    // Conversion des <strong> et <b>
    final strongTagRegExp = RegExp(r'<(strong|b)>(.*?)<\/(strong|b)>', multiLine: true, dotAll: true);
    markdown = markdown.replaceAllMapped(strongTagRegExp, (Match match) => '**${match.group(2)}**');

    // Conversion des <em> et <i>
    final emTagRegExp = RegExp(r'<(em|i)>(.*?)<\/(em|i)>', multiLine: true, dotAll: true);
    markdown = markdown.replaceAllMapped(emTagRegExp, (Match match) => '*${match.group(2)}*');

    // Conversion des <br> en sauts de ligne
    markdown = markdown.replaceAll('<br>', '\n').replaceAll('<br/>', '\n').replaceAll('<br />', '\n');

    // Suppression de toutes les autres balises HTML restantes
    final tagRegExp = RegExp(r'<[^>]*>', multiLine: true, dotAll: true);
    markdown = markdown.replaceAll(tagRegExp, '');

    return markdown;
  }
  

  @override
  Widget build(BuildContext context) {
    String colorString = widget.composante.color;
    String valueString = colorString.split('#')[1]; // Remove the # symbol
    int value = int.parse(valueString, radix: 16); // Convert to integer
    Color color = Color(value + 0xFF000000);

    var markdownData = htmlToMarkdown(widget.event.description);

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
              images: [ // à modifier pour que ça prendre une liste d'images dans l'image_slider.dart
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
                                  label: Text('Le ${formatDate(widget.event.time[0]['from'])}', style: const TextStyle(color: Colors.white)),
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