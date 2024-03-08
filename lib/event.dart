import 'package:flutter/material.dart';

Widget event(context, type, description, id, composanteID, title, time, images, tags, speaker) {
  return Scaffold(
    appBar: AppBar(
      title: Text(title.toString(),
        overflow: TextOverflow.ellipsis,),
    ),

    body: Column(
      children: [
        Container(
          margin: const EdgeInsets.only(left: 10.0, right: 10.0, top: 20.0),
          child: Text('id event : ${id.toString()}'),
        ),
        Container(
          margin: const EdgeInsets.only(left: 10.0, right: 10.0, top: 20.0),
          child: Text('composanteID : ${composanteID.toString()}'),
        ),
        Container(
          margin: const EdgeInsets.only(left: 10.0, right: 10.0, top: 20.0),
          child: Text(description.toString()),
        ),
        Container(
          margin: const EdgeInsets.only(left: 10.0, right: 10.0, top: 20.0),
          child: Text(time.toString()),
        ),
        Container(
          margin: const EdgeInsets.only(left: 10.0, right: 10.0, top: 20.0),
          child: Text('tags : ${tags.toString()}'),
        ),
      ],
    ),
  );
}