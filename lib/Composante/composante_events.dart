import 'package:app_jpo_orleans/Design/carousel_event.dart';
import 'package:app_jpo_orleans/utilsFunctions.dart';
import 'package:flutter/material.dart';
import '../Models/eventModel.dart';

// Page listant tous les événements d'une composante
class ComposanteEvent extends StatefulWidget {
  final Color color;
  final int idComposante;
  final Map<String, dynamic> jsonData;

  const ComposanteEvent({super.key, required this.color, required this.idComposante, required this.jsonData});

  @override
  State<StatefulWidget> createState() => _ComposantEventState();

}

class _ComposantEventState extends State<ComposanteEvent> {

  @override
  Widget build(BuildContext context) {
    final List<EventModel> events = UtilsFunctions.getEventsFromComposante(widget.idComposante.toString(), widget.jsonData); // événements associés à une composante

    return Center(
      child: Card(
        margin: const EdgeInsets.all(8.0),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Les événements associés :',
                style: TextStyle(
                    fontWeight: FontWeight.bold, color: widget.color),
              ),
              const Padding(padding: EdgeInsets.only(bottom: 20.0)),
              CarouselEvent(events: events, isFavorite: false, jsonData: widget.jsonData),
            ],
          ),
        ),
      ),
    );
  }

}