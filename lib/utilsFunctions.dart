import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:html2md/html2md.dart' as html2md;
import 'package:url_launcher/url_launcher.dart';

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

}