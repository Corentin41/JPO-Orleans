import 'dart:ui';

import 'package:app_jpo_orleans/Evenement/event.dart';
import 'package:app_jpo_orleans/Models/composanteModel.dart';
import 'package:app_jpo_orleans/Models/eventModel.dart';
import 'package:app_jpo_orleans/utilsFunctions.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class DialogDetailEvent extends StatefulWidget {
  final Color color;
  final List<double> coords;
  final int nbEvents;
  final Map<String, dynamic> jsonData;

  const DialogDetailEvent(
      {super.key,
      required this.color,
      required this.coords,
      required this.nbEvents,
      required this.jsonData});

  @override
  State<DialogDetailEvent> createState() => _DialogDetailEventState();
}

class _DialogDetailEventState extends State<DialogDetailEvent> {
  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final maxDialogHeight = 2 * screenHeight / 3; // Limite la taille du dialog en hauteur
    List<EventModel> events = UtilsFunctions.getEventsWithSameCoords(widget.coords, widget.jsonData);
    return Dialog(
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(10.0))),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxDialogHeight),
        child: ListView.builder(
          padding: const EdgeInsets.all(5),
          shrinkWrap: true,
          itemCount: widget.nbEvents,
          itemBuilder: (BuildContext context, int index) {
            return _card(context, events[index]);
          },
        ),
      )
    );
  }

  Widget _card(BuildContext context, EventModel event) {
    final List<dynamic> horairesAVenir = UtilsFunctions.getHorairesAVenirIfExist(event);

    return Card(
      margin: const EdgeInsets.all(5.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Center(
            child: Padding(
              padding: const EdgeInsets.only(left: 5.0, right: 5.0),
              child: Text(
                event.title,
                style: TextStyle(
                    fontSize: 20.0,
                    fontWeight: FontWeight.bold,
                    color: widget.color,
                    overflow: TextOverflow.ellipsis
                ),
              ),
            )
          ),
          const Divider(
            height: 0,
            thickness: 1,
          ),
          Padding(
            padding: const EdgeInsets.only(left: 10.0, right: 10.0, top: 5.0),
            child: Row(
              children: <Widget>[
                Text('Lieu : ',
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: widget.color
                  ),
                ),
                Expanded(
                  child: Text(event.where['name']
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(left: 10.0, right: 10.0, top: 5.0),
            child: Row(
              children: <Widget>[
                Text('Type : ',
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: widget.color
                  ),
                ),
                Expanded(
                    child: Text(event.type),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(left: 10.0, right: 10.0, top: 5.0),
            child: Row(
              children: <Widget>[
                Text('Par : ',
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: widget.color
                  ),
                ),
                  Expanded(
                    child:
                      event.speaker.isNotEmpty ? Text(event.speaker.join(', ')) : const Text("Inconnu"),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(left: 10.0, right: 10.0, top: 5.0),
            child: Row(
              children: <Widget>[
                Text('A venir : ',
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: widget.color
                  ),
                ),
                Expanded(
                  child:
                  horairesAVenir.isNotEmpty ? Text('Le ${UtilsFunctions.formatDate(horairesAVenir[0]['from'], horairesAVenir[0]['to'])}') : const Text('Aucune date'),
                ),
              ],
            ),
          ),
          Center(
            child: ElevatedButton(
              onPressed: () {
                Navigator.push( // Naviguer vers la page de l'événement
                  context,
                  MaterialPageRoute(
                    builder: (context) => Evenement(
                      event : event,
                      composante: UtilsFunctions.getComposanteById(int.parse(event.composante), widget.jsonData),
                      jsonData: widget.jsonData,
                    ),
                  ),
                );
              },
              style: ButtonStyle(
                backgroundColor: MaterialStateProperty.all<Color>(widget.color),
                padding: MaterialStateProperty.all<EdgeInsetsGeometry>(const EdgeInsets.all(5.0))
              ),
              child: const Text(
                  'Détails',
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.white
                  )
              ),
            ),
          ),
        ],
      ),
    );
  }
}
