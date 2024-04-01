import 'package:app_jpo_orleans/Models/eventModel.dart';
import 'package:app_jpo_orleans/utilsFunctions.dart';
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
    return Dialog(
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(10.0))),
      child: ListView.builder(
        padding: const EdgeInsets.all(5),
        shrinkWrap: true,
        itemCount: widget.nbEvents,
        itemBuilder: (BuildContext context, int index) {
          List<EventModel> events = UtilsFunctions.getEventsWithSameCoords(widget.coords, widget.jsonData);
          return _card(context, events);
        },
      ),
    );
  }

  Widget _card(BuildContext context, List<EventModel> events) {
    return Card(
      margin: const EdgeInsets.all(2.0),
      child: const Column(
        children: [
          Padding(
            padding: EdgeInsets.all(16.0),
            child: Text("test"),
          ),
        ],
      ),
    );
  }
}
