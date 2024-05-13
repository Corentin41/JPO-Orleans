import 'package:app_jpo_orleans/Models/composanteModel.dart';
import 'package:app_jpo_orleans/utilsFunctions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:internet_connection_checker/internet_connection_checker.dart';
import 'package:latlong2/latlong.dart';
import '../Models/eventModel.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:app_jpo_orleans/Design/app_colors.dart';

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
  var my_lati;
  var my_long;
  List<LatLng> routpoints = [];

  bool routing = false;
  bool voiture = false;
  bool marche = false;

  @override
  void initState() {
    // Vérifier la connexion Internet pour charger la map
    UtilsFunctions.checkInternet(context);
    super.initState();
  }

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
                crossAxisAlignment: CrossAxisAlignment
                    .start, // Align items to the start of the row
                children: [
                  Flexible(
                    // Wrap the first Text widget in a Flexible
                    child: Text(
                      'Lieu : ',
                      style: TextStyle(
                          fontSize: 16.0,
                          fontWeight: FontWeight.w900,
                          color: UtilsFunctions.getColorFromJson(
                              widget.composante.color)),
                      overflow: TextOverflow
                          .ellipsis, // Use ellipsis to indicate text overflow
                    ),
                  ),
                  Flexible(
                    // Wrap the second Text widget in a Flexible
                    child: Text(
                      '${widget.event.where['name']}.',
                      overflow: TextOverflow.clip,
                    ),
                  )
                ],
              ),
              Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
                Flexible(
                  child: Text(
                    'En voiture ou à pied ? ',
                    style: TextStyle(
                        fontSize: 16.0,
                        fontWeight: FontWeight.w900,
                        color: UtilsFunctions.getColorFromJson(
                            widget.composante.color)),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                FloatingActionButton(
                  backgroundColor:
                      voiture ? UtilsFunctions.getColorFromJson(widget.composante.color) : Colors.grey,
                  mini: true,
                  child: const Icon(Icons.directions_car, color: Colors.white),
                  onPressed: () async {
                    LocationPermission permission =
                        await Geolocator.checkPermission();
                    if (permission == LocationPermission.denied) {
                      permission = await Geolocator.requestPermission();
                    }

                    if (permission == LocationPermission.deniedForever) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          backgroundColor: AppColors.bleuOrleans,
                          content: Text(
                            'Veuillez activer les services de localisation pour utiliser la carte',
                            style: TextStyle(color: Colors.white),
                          ),
                          duration: Duration(seconds: 2),
                        ),
                      );
                      permission = await Geolocator.requestPermission();
                    }

                    Position position = await Geolocator.getCurrentPosition(
                        desiredAccuracy: LocationAccuracy.low);

                    my_lati = position.latitude;
                    my_long = position.longitude;
                    var event_lati =
                        UtilsFunctions.getLat(widget.event, widget.jsonData);
                    var event_long =
                        UtilsFunctions.getLng(widget.event, widget.jsonData);

                    var url = Uri.parse(
                        'http://router.project-osrm.org/route/v1/driving/$my_long,$my_lati;$event_long,$event_lati?steps=true&annotations=true&geometries=geojson&overview=full');
                    var response = await http.get(url);

                    setState(() {
                      routpoints = [];
                      var ruter = jsonDecode(response.body)['routes'][0]
                          ['geometry']['coordinates'];
                      for (int i = 0; i < ruter.length; i++) {
                        var reep = ruter[i].toString();
                        reep = reep.replaceAll("[", "");
                        reep = reep.replaceAll("]", "");
                        var lat = double.parse(reep.split(",")[1]);
                        var long = double.parse(reep.split(",")[0]);
                        routpoints.add(LatLng(lat, long));
                      }
                      routing = true;
                      voiture = true;
                      marche = false;
                    });
                  },
                ),
                FloatingActionButton(
                  backgroundColor:
                      marche ? UtilsFunctions.getColorFromJson(widget.composante.color) : Colors.grey,
                  mini: true,
                  child: const Icon(Icons.directions_walk_outlined,
                      color: Colors.white),
                  onPressed: () async {
                    LocationPermission permission =
                        await Geolocator.checkPermission();
                    if (permission == LocationPermission.denied) {
                      permission = await Geolocator.requestPermission();
                    }

                    if (permission == LocationPermission.deniedForever) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          backgroundColor: AppColors.bleuOrleans,
                          content: Text(
                            'Veuillez activer les services de localisation pour utiliser la carte',
                            style: TextStyle(color: Colors.white),
                          ),
                          duration: Duration(seconds: 2),
                        ),
                      );
                      permission = await Geolocator.requestPermission();
                    }

                    Position position = await Geolocator.getCurrentPosition(
                        desiredAccuracy: LocationAccuracy.low);

                    my_lati = position.latitude;
                    my_long = position.longitude;
                    var event_lati =
                        UtilsFunctions.getLat(widget.event, widget.jsonData);
                    var event_long =
                        UtilsFunctions.getLng(widget.event, widget.jsonData);

                    var url = Uri.parse(
                        'http://router.project-osrm.org/route/v1/foot/$my_long,$my_lati;$event_long,$event_lati?steps=true&annotations=true&geometries=geojson&overview=full');
                    var response = await http.get(url);

                    setState(() {
                      routpoints = [];
                      var ruter = jsonDecode(response.body)['routes'][0]
                          ['geometry']['coordinates'];
                      for (int i = 0; i < ruter.length; i++) {
                        var reep = ruter[i].toString();
                        reep = reep.replaceAll("[", "");
                        reep = reep.replaceAll("]", "");
                        var lat = double.parse(reep.split(",")[1]);
                        var long = double.parse(reep.split(",")[0]);
                        routpoints.add(LatLng(lat, long));
                      }
                      routing = true;
                      voiture = false;
                      marche = true;
                    });
                  },
                )
              ]),
              Expanded(
                  child: Padding(
                padding: const EdgeInsets.only(top: 20),
                child: FlutterMap(
                    options: MapOptions(
                      // Désactiver la rotation de la map lors du zoom
                      interactionOptions: const InteractionOptions(
                        enableMultiFingerGestureRace: true,
                        flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
                      ),
                      initialCenter: LatLng(
                          (routing)
                              ? my_lati
                              : UtilsFunctions.getLat(
                                  widget.event, widget.jsonData),
                          (routing)
                              ? my_lati
                              : UtilsFunctions.getLng(
                                  widget.event, widget.jsonData)),
                      initialZoom: (routing) ? 15.0 : 10.0,
                    ),
                    children: [
                      TileLayer(
                        urlTemplate:
                            'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                        userAgentPackageName: 'com.example.app',
                      ),
                      MarkerLayer(markers: [
                        Marker(
                          point: LatLng(
                              UtilsFunctions.getLat(
                                  widget.event, widget.jsonData),
                              UtilsFunctions.getLng(
                                  widget.event, widget.jsonData)),
                          child: Icon(
                            Icons.location_on,
                            color: UtilsFunctions.getColorFromJson(
                                widget.composante.color),
                            size: 35,
                          ),
                        ),
                        if (routing)
                          Marker(
                            point: LatLng(my_lati, my_long),
                            child: Icon(
                              Icons.person_pin_circle,
                              color: UtilsFunctions.getColorFromJson(
                                  widget.composante.color),
                              size: 35,
                            ),
                          )
                      ]),
                      PolylineLayer(polylines: [
                        Polyline(
                            points: routpoints,
                            strokeWidth: 4.0,
                            color: Colors.blue)
                      ])
                    ]),
              )),
            ],
          ),
        ),
      ),
    );
  }
}
