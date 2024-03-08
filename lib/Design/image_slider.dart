import 'package:another_carousel_pro/another_carousel_pro.dart';
import 'package:flutter/material.dart';

class ImageSliders extends StatelessWidget {
  
  final List<dynamic> images;

  const ImageSliders({required this.images});

  

  @override
  Widget build(BuildContext context){
    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.2, // Fixez une hauteur pour le carousel
      width: MediaQuery.of(context).size.width, // Prenez la largeur totale de l'écran
      child: AnotherCarousel(
        images: images,
        dotSize: 6,
        indicatorBgPadding: 5.0,
        boxFit: BoxFit.cover,
      )
    ); // Assurez-vous que les images sont bien ajustées
  }
  
  
}



