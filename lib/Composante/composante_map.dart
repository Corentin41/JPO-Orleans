import 'package:app_jpo_orleans/Models/composanteModel.dart';
import 'package:app_jpo_orleans/utilsFunctions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../Models/eventModel.dart';

// Page listant tous les événements d'une composante
class ComposanteMap extends StatefulWidget {
  final Color color;
  final ComposanteModel composante;
  final Map<String, dynamic> jsonData;

  const ComposanteMap(
      {super.key,
      required this.color,
      required this.composante,
      required this.jsonData});

  @override
  State<StatefulWidget> createState() => _ComposanteMapState();
}

class _ComposanteMapState extends State<ComposanteMap> {

  @override
  void initState() {
    // Vérifier la connexion Internet pour charger la map
    UtilsFunctions.checkInternet(context);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final List<EventModel> events = UtilsFunctions.getEventsFromComposante(
        widget.composante.id.toString(),
        widget.jsonData); // événements associés à une composante

    return Center(
      child: Card(
        margin: const EdgeInsets.all(8.0),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    'Lieu(x) : ',
                    style: TextStyle(
                        fontWeight: FontWeight.bold, color: widget.color),
                  ),
                  for (var i = 0; i < widget.composante.campus.length; i++)
                    // si c'est le dernier élément ne pas mettre de ',' à la fin
                    i == widget.composante.campus.length - 1
                        ? Text(widget.composante.campus[i])
                        : Text(widget.composante.campus[i] + ', ')
                ],
              ),
              Expanded(
                  child:
                  Padding(
                    padding: const EdgeInsets.only(top: 20),
                    child: FlutterMap(
                        options: MapOptions(
                          initialCenter: LatLng(
                              UtilsFunctions.getMoyLat(events, widget.jsonData),
                              UtilsFunctions.getMoyLng(events, widget.jsonData)
                          ),
                          initialZoom: 7,
                          // Désactiver la rotation de la map lors du zoom
                          interactionOptions: const InteractionOptions(
                            enableMultiFingerGestureRace: true,
                            flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
                          ),
                        ),
                        children: [
                          TileLayer(
                            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                            userAgentPackageName: 'com.example.app',
                          ),
                          for (var elem in UtilsFunctions.getDicoMarkers(events, widget.jsonData).entries)
                            MarkerLayer(
                                markers: [
                                  UtilsFunctions.createMarkerFromCoordinates(
                                      elem.key,
                                      elem.value,
                                      widget.color,
                                      widget.composante.id.toString(),
                                      context,
                                      widget.jsonData
                                  ),
                                ]
                            ),
                        ]
                    ),
                  )
              ),
            ],
          ),
        ),
      ),
    );
  }
}
