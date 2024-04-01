import 'dart:ui';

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
            List<EventModel> events = UtilsFunctions.getEventsWithSameCoords(widget.coords, widget.jsonData);
            return _card(context, events);
          },
        ),
      )
    );
  }

  Widget _card(BuildContext context, List<EventModel> events) {
    return Card(
      margin: const EdgeInsets.all(5.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Center(
            child: Expanded(
              child: Text(
                'Titre de l\'événement',
                style: TextStyle(
                    fontSize: 20.0,
                    fontWeight: FontWeight.bold,
                    color: widget.color
                ),
              ),
            ),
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
                const Expanded(
                  child: Text('Description du lieu'),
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
                const Expanded(
                    child: Text('Description du lieu'),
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
                const Expanded(
                  child: Text('Description du lieu'),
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
                const Expanded(
                  child: Text('Description du lieu'),
                ),
              ],
            ),
          ),
          Center(
            child: ElevatedButton(
              onPressed: () {},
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
