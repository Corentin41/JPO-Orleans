import 'dart:convert';

import 'package:app_jpo_orleans/Composante/composante_events.dart';
import 'package:app_jpo_orleans/Composante/composante_map.dart';
import 'package:app_jpo_orleans/Design/carousel_features.dart';
import 'package:app_jpo_orleans/Models/composanteModel.dart';
import 'package:flutter/material.dart';
import 'package:app_jpo_orleans/Design/image_slider.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:app_jpo_orleans/utilsFunctions.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

// La page de détail d'une composante
class Composante extends StatefulWidget {
  //final ComposanteModel composante;
  final ComposanteModel composante;
  final Map<String, dynamic> jsonData;

  const Composante({super.key, required this.composante, required this.jsonData});

  @override
  // ignore: library_private_types_in_public_api
  _ComposanteState createState() => _ComposanteState();
}

class _ComposanteState extends State<Composante> {
  @override
  Widget build(BuildContext context) {
    var markdownData =
        UtilsFunctions.htmlToMarkdown(widget.composante.description);
    Color color = UtilsFunctions.getColorFromJson(widget.composante.color);

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: color,
          title: Text(
            widget.composante.fullName,
            style: const TextStyle(color: Colors.white),
          ),
          iconTheme: const IconThemeData(color: Colors.white),
        ),
        body: Column(
          children: <Widget>[
            ImageSliders(
              images: [
                if (widget.composante.pictures.isNotEmpty)
                  for (dynamic img in widget.composante.pictures)
                    Image.memory(
                        base64Decode(UtilsFunctions.getCleanImage(img)),
                        fit: BoxFit.cover,
                    )
                else
                  const ExactAssetImage('assets/images/logo_univ_orleans.png')
              ],
            ),
            TabBar(
              labelColor: color,
              unselectedLabelColor: Colors.grey,
              indicatorColor: color,
              tabs: const [
                Tab(
                  icon: Icon(Icons.format_align_left),
                  text: 'Description',
                ),
                Tab(
                  icon: Icon(Icons.event),
                  text: 'Evénements',
                ),
                Tab(
                  icon: Icon(Icons.map),
                  text: 'Carte',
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
                              Flexible(
                                child: Column(children: [
                                  for (Map<dynamic, dynamic> slogan
                                      in widget.composante.slogans)
                                    Chip(
                                      label: RichText(
                                        text: TextSpan(
                                            text: '${slogan['figure']}',
                                            style: const TextStyle(
                                                backgroundColor: Colors.green,
                                                color: Colors.white,
                                                fontWeight: FontWeight.bold),
                                            children: <TextSpan>[
                                              TextSpan(
                                                text: ' ${slogan['text']}',
                                                style: TextStyle(
                                                    backgroundColor: color,
                                                    color: Colors.white,
                                                    fontWeight:
                                                        FontWeight.normal),
                                              ),
                                            ]),
                                      ),
                                      side: BorderSide(color: color),
                                      backgroundColor: color,
                                    ),
                                ]),
                              ),
                              IconButton(
                                onPressed: () {
                                  UtilsFunctions.launchURL(
                                      widget.composante.heroHeading['link']);
                                },
                                iconSize: 30,
                                tooltip: widget.composante.heroHeading['text'],
                                icon: Icon(
                                  FontAwesomeIcons.globe,
                                  color: color,
                                ),
                              ),
                            ],
                          ),
                          const Divider(height: 40, thickness: 1),
                          CarouselFeatures(composante: widget.composante),
                          const Divider(height: 10, thickness: 1),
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
                  ComposanteEvent(color: color, idComposante: widget.composante.id, jsonData: widget.jsonData,),
                  ComposanteMap(color: color, composante: widget.composante, jsonData: widget.jsonData),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
