import 'package:app_jpo_orleans/Models/composanteModel.dart';
import 'package:app_jpo_orleans/utilsFunctions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../Models/eventModel.dart';

// Page listant tous les événements d'une composante
class EventMap extends StatefulWidget {
  final ComposanteModel composante;
  final EventModel event;
  final Map<String, dynamic> jsonData;

  const EventMap(
      {super.key,
      required this.composante,
      required this.event,
      required this.jsonData});

  @override
  State<StatefulWidget> createState() => _EventMapState();
}

class _EventMapState extends State<EventMap> {
  @override
  Widget build(BuildContext context) {
    
    return Center(
      child: Card(
        margin: const EdgeInsets.all(8.0),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start, // Align items to the start of the row
                children: [
                  Flexible( // Wrap the first Text widget in a Flexible
                    child: Text(
                      'Lieu : ',
                      style: TextStyle(
                        fontWeight: FontWeight.bold, 
                        color: UtilsFunctions.getColorFromJson(widget.composante.color)
                      ),
                      overflow: TextOverflow.ellipsis, // Use ellipsis to indicate text overflow
                    ),
                  ),
                  Flexible( // Wrap the second Text widget in a Flexible
                    child: Text(
                      '${widget.event.where['name']}.',
                      overflow: TextOverflow.clip, // Clip the text if it overflows
                    ),
                  )
                ],
              ),
              Expanded(
                  child:
                  Padding(
                    padding: const EdgeInsets.only(top: 20),
                    child: FlutterMap(
                      options: MapOptions(
                        initialCenter: LatLng(
                            UtilsFunctions.getLat(widget.event, widget.jsonData),
                            UtilsFunctions.getLng(widget.event, widget.jsonData)
                        ),
                        initialZoom: 7,
                      ),
                      children: [
                        TileLayer(
                          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                          userAgentPackageName: 'com.example.app',
                        ),
                        MarkerLayer(
                          markers: [
                            Marker(
                              point: LatLng(UtilsFunctions.getLat(widget.event, widget.jsonData), UtilsFunctions.getLng(widget.event, widget.jsonData)),
                              child: Icon(
                                Icons.location_on,
                                color: UtilsFunctions.getColorFromJson(widget.composante.color),
                                size: 35,
                              ),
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
