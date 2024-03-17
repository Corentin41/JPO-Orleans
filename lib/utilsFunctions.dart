import 'dart:convert';
import 'dart:ui';
import 'package:app_jpo_orleans/Models/composanteModel.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:html2md/html2md.dart' as html2md;
import 'package:url_launcher/url_launcher.dart';

import 'Design/app_colors.dart';
import 'Models/eventModel.dart';

/// Classe contenant toutes les fonctions souvent utilisées
class UtilsFunctions {

  // Enlève le début de la chaîne de l'image
  static String getCleanImage(String image) {
    return image.replaceFirst(RegExp('data:image\\/jpeg;base64,'), '');
  }

  // converti du texte HTML en markdown
  static String htmlToMarkdown(String html) {
    return html2md.convert(html);
  }

  // converti une date complete au format "jj/MM à HH/mm"
  static String formatDate(String dateStr) {
    // Parse the date string into a DateTime object.
    DateTime dateTime = DateTime.parse(dateStr);
    // Extract the parts of the DateTime object.
    String month = dateTime.month.toString().padLeft(2, '0');
    String day = dateTime.day.toString().padLeft(2, '0');
    String hour = dateTime.hour.toString().padLeft(2, '0');
    String minute = dateTime.minute.toString().padLeft(2, '0');
    // Construct the new date format.
    String newFormat = "$day/$month à ${hour}h$minute";
    return newFormat;
  }

  // retourne la couleur donnée dans le json
  static Color getColorFromJson(String colorString) {
    String valueString = colorString.split('#')[1]; // Remove the # symbol
    int value = int.parse(valueString, radix: 16); // Convert to integer
    return Color(value + 0xFF000000);
  }

  // Lance l'url dans le navigateur
  static void launchURL(String url) async {
    if (!await launchUrl(Uri.parse(url), mode: LaunchMode.platformDefault)) {
      // TODO : Toast
      throw Exception('Impossible d\'ouvrir $url');
    }
  }

  // retourne un objet icon depuis le nom donné dans le JSON
  static IconData getIconFromName(String name) {
    switch (name.trim().toLowerCase()) {
      case 'basketball': // sport
        return Icons.sports_basketball;
      case 'book': // bibliotheque
        return Icons.menu_book;
      case 'cafe': // collations
        return Icons.coffee;
      case 'easel': // innovations
        return Icons.workspace_premium;
      case 'glasses': // accès handicapés
        return Icons.accessible;
      case 'logo-facebook': // logo facebook
        return Icons.facebook;
      case 'musical-notes': // culture
        return Icons.music_note;
      case 'people': // assos étudiantes
        return Icons.people;
      case 'bicycle': // sport
        return Icons.directions_bike;
      case 'car': // parking
        return Icons.directions_car;
      case 'desktop': // libre service
        return Icons.desktop_mac;
      case 'logo-youtube': // logo youtube
        return FontAwesomeIcons.youtube;
      case 'wifi': // wifi gratuit
        return Icons.wifi;
      case 'checkmark-circle': // recherche
        return Icons.science;
      case 'cog': // ateliers (ex : méca)
        return Icons.handyman;
      case 'flask': // ateliers industriels
        return Icons.precision_manufacturing;
      case 'school': // niveau etude sup (ex : Bac+2)
        return Icons.school;
      case 'camera': // camera
        return Icons.local_see;
      case 'logo-instagram': // logo instagram
        return FontAwesomeIcons.instagram;
      case 'logo-twitter': // logo twitter/X
        return FontAwesomeIcons.xTwitter;
      case 'rose': // écologie
        return Icons.eco;
      case 'eye-off': // accès handicapés
        return Icons.accessible;
      case 'expand': // orientation
        return Icons.group;
      case 'more': // et bien plus encore
        return Icons.add;
      case 'home': // résidence étudiante
        return Icons.home_work;
      case 'logo-euro': // logo euro
        return Icons.euro;
      case 'restaurant': // restaurant crous
        return Icons.local_restaurant;
      default:
        return Icons.crop_original_rounded;
    }
  }

  // Fonction permettant de gérer le cas où un évènement ne possède pas d'image
  static Widget hasImages(String elementType, String image, double width, double height) {

    // Pour les composantes qui n'ont pas d'images
    if (image.isEmpty && elementType == 'composante') {
      return ClipRRect(
        borderRadius: BorderRadius.circular(8.0),
        child: Image.asset(
          'assets/images/default_component.jpg',
          width: 50.0,
          height: 50.0,
          fit: BoxFit.cover,
        ),
      );
    }

    // Pour les évènements qui n'ont pas d'images
    if (image.isEmpty && elementType == 'event') {
      return ClipRRect(
        borderRadius: BorderRadius.circular(100.0),
        child: Image.asset(
          'assets/images/default_event.jpg',
          width: 50.0,
          height: 50.0,
          fit: BoxFit.cover,
        ),
      );
    }

    // Si l'élément est une composante alors on retourne une image carrée avec bords arrondis
    if (elementType == 'composante') {
      return ClipRRect(
        borderRadius: BorderRadius.circular(8.0),
        child: Image.memory(
          base64Decode(getCleanImage(image)), // Décoder l'image en base64
          width: 50.0,
          height: 50.0,
          fit: BoxFit.cover,
        ),
      );
    }

    // Sinon c'est un évènement et on retourne une image ronde
    if (elementType == 'event') {
      return ClipRRect(
        borderRadius: BorderRadius.circular(100.0),
        child: Image.memory(
          base64Decode(getCleanImage(image)), // Décoder l'image en base64
          width: 50.0,
          height: 50.0,
          fit: BoxFit.cover,
        ),
      );
    }

    // Cas de base : afficher le logo de l'université d'Orléans
    return ClipRRect(
      borderRadius: BorderRadius.circular(100.0),
      child: Image.asset(
        'assets/images/logo_univ_orleans.jpg',
        width: 50.0,
        height: 50.0,
        fit: BoxFit.cover,
      ),
    );

  }

  // Fonction permettant d'afficher l'état d'un évènement (date / En cours / Terminé)
  static Widget getEventStatus(List<dynamic> timeList) {

    // Boucler sur toutes les dates de l'évènement
    for (int i = 0; i < timeList.length; i++) {

      // Récupérer la date de début et la date de fin de chaque évènement
      DateTime dateDebut = DateTime.parse(timeList[i]['from']);
      DateTime dateFin = DateTime.parse(timeList[i]['to']);

      // Afficher un évènement en cours
      if (DateTime.now().isAfter(dateDebut) && DateTime.now().isBefore(dateFin)) {
        return const Text(
          'En cours',
          style: TextStyle(color: AppColors.orangeEtat),
        );
      }

      // Afficher un évènement terminé
      if (DateTime.now().isAfter(dateDebut) && DateTime.now().isAfter(dateFin)) {
        return const Text(
          'Terminé',
          style: TextStyle(color: AppColors.rougeEtat),
        );
      }

      // Afficher un évènement à venir
      if (DateTime.now().isBefore(dateDebut)) {
        return Text(
          //formatDate(dateDebut.toString()),
          'Le ${dateDebut.day}/${dateDebut.month}/${dateDebut.year} à ${dateDebut.hour} h ${dateDebut.minute}',
          style: TextStyle(color: AppColors.bleuOrleans),
        );
      }
    }

    // Par défaut afficher un évènement terminé
    return const Text(
      'Terminé',
      style: TextStyle(color: AppColors.rougeEtat),
    );
  }


}