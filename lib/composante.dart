import 'package:flutter/material.dart';

Widget composante(context, id, campus, shortName, fullName, greeting, description, tags, color, pictures, heroHeading, slogans, features) {
  return Scaffold(
    appBar: AppBar(
      title: Text(fullName.toString(),
      overflow: TextOverflow.ellipsis,),
    ),
    body: Column(
      children: [
        Container(
          margin: const EdgeInsets.only(left: 10.0, right: 10.0, top: 20.0),
          child: Text('id composante : ${id.toString()}'),
        ),
        Container(
          margin: const EdgeInsets.only(left: 10.0, right: 10.0, top: 20.0),
          child: Text('greeting : ${greeting.toString()}'),
        ),
        Container(
          margin: const EdgeInsets.only(left: 10.0, right: 10.0, top: 20.0),
          child: Text(greeting.toString()),
        ),
        Container(
          margin: const EdgeInsets.only(left: 10.0, right: 10.0, top: 20.0),
          child: Text(slogans.toString()),
        ),
        Container(
          margin: const EdgeInsets.only(left: 10.0, right: 10.0, top: 20.0),
          child: Text('tags : ${tags.toString()}'),
        ),
      ],
    ),
  );
}