import 'dart:collection';
import 'dart:convert';
import 'dart:ui';
import 'package:app_jpo_orleans/Design/dialog_detail_event_map.dart';
import 'package:app_jpo_orleans/Models/composanteModel.dart';
import 'package:flutter/cupertino.dart';
import 'package:app_jpo_orleans/Models/BatimentModel.dart';
import 'package:app_jpo_orleans/Models/eventModel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:html2md/html2md.dart' as html2md;
import 'package:internet_connection_checker/internet_connection_checker.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';
import 'Design/app_colors.dart';

/// Classe contenant toutes les fonctions souvent utilisées
class UtilsFunctions {
  // Enlève le début de la chaîne de l'image
  static String getCleanImage(String image) {
    String res = image.replaceFirst(RegExp('data:image\\/jpeg;base64,'), '');
    res = res.replaceFirst(RegExp('data:image\\/jpg;base64,'), '');
    return res.replaceFirst(RegExp('data:image\\/png;base64,'), '');
  }

  // converti du texte HTML en markdown
  static String htmlToMarkdown(String html) {
    return html2md.convert(html);
  }

  static Color getStatusColor(String fromDateStr, String toDateStr) {
    DateTime fromDate = DateTime.parse(fromDateStr);
    DateTime toDate = DateTime.parse(toDateStr);
    DateTime now = DateTime.now();

    if (DateTime.utc(now.year, now.month, now.day, now.hour, now.minute).isBefore(fromDate)) {
      return Colors.green; // À venir
    } else if (DateTime.utc(now.year, now.month, now.day, now.hour, now.minute).isAfter(toDate)) {
      return Colors.red; // Passé
    } else {
      return Colors.orange; // En cours
    }
  }

  // converti une date complete au format "jj/MM à HH/mm"
  static String formatDate(String dateStr, String dateStrTo) {
    // Parse the date string into a DateTime object.
    DateTime dateTime = DateTime.parse(dateStr);
    DateTime dateTimeTo = DateTime.parse(dateStrTo);
    // Extract the parts of the DateTime object.
    String month = dateTime.month.toString().padLeft(2, '0');
    String day = dateTime.day.toString().padLeft(2, '0');
    String hour = dateTime.hour.toString().padLeft(2, '0');
    String minute = dateTime.minute.toString().padLeft(2, '0');

    String hourTo = dateTimeTo.hour.toString().padLeft(2, '0');
    String minuteTo = dateTimeTo.minute.toString().padLeft(2, '0');
    // Construct the new date format.
    String newFormat = "$day/$month de ${hour}h$minute à ${hourTo}h$minuteTo";
    return newFormat;
  }

  static Map<dynamic, dynamic>? trouverDateLaPlusProche(List<dynamic> plagesDeDates) {
    DateTime maintenant = DateTime.now();
    Map<dynamic, dynamic>? dateLaPlusProche = null;

    for (var plage in plagesDeDates) {
      DateTime debut = DateTime.parse(plage['from']);
      DateTime fin = DateTime.parse(plage['to']);

      if (fin.isAfter(maintenant)) {
        // Si la date de fin de la plage est après aujourd'hui,
        // vérifiez si elle est plus proche que la date la plus proche précédente
        if (dateLaPlusProche == null || fin.isBefore(DateTime.parse(dateLaPlusProche['to']))) {
          dateLaPlusProche = plage;
        }
      }
    }

    return dateLaPlusProche;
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

  // retourne tous les événements associés à une composante
  static List<EventModel> getEventsFromComposante(
      String idComposante, Map<String, dynamic> jsonData) {
    List<EventModel> res = [];
    for (var i = 0; i < jsonData['evenements'].length; i++) {
      // si l'événement fait parti de la composante donnée en paramètre
      String idCourantCompo =
          jsonData['evenements'][i]['composante'].toString();
      if (idCourantCompo.compareTo(idComposante) == 0) {
        res.add(EventModel.fromJson(jsonData['evenements'][i]));
      }
    }
    return res;
  }

  // retourne le dico avec le nombre de markers qui ont les memes coords
  static Map<List<double>, int> getDicoMarkers(
      List<EventModel> events, Map<String, dynamic> jsonData) {
    // map contenant lat/lng en K et le nombre d'events avec les memes coordonnées en V
    Map<List<double>, int> dicofreq = HashMap();

    for (EventModel event in events) {
      List<double> coords = [];
      coords.add(UtilsFunctions.getLat(event, jsonData));
      coords.add(UtilsFunctions.getLng(event, jsonData));
      //dicofreq.update(coords, (value) => value + 1, ifAbsent: () => 1); //crash à cause des refs...
      bool found = false;
      for (var elem in dicofreq.entries) {
        // si memes coords
        if (elem.key[0] == coords[0] && elem.key[1] == coords[1]) {
          dicofreq[elem.key] = elem.value + 1;
          found = true;
          break;
        }
      }
      if (!found) {
        dicofreq[coords] = 1;
      }
    }
    return dicofreq;
  }

  // retourne tous les événements qui ont les mêmes coords x,y
  static List<EventModel> getEventsWithSameCoords(List<double> coords, String idComposante, Map<String, dynamic> jsonData) {
    List<EventModel> allEvents = parseListOfEvents(jsonData);
    List<EventModel> res = [];
    for (EventModel e in allEvents) {
      // si l'event est dans la composante actuelle
      if (e.composante.compareTo(idComposante) == 0)
        // ET si il a les memes coords
        if (getLat(e, jsonData) == coords[0] && getLng(e, jsonData) == coords[1])
          res.add(e);
    }
    return res;
  }

  // créé un marker d'une certaine couleur et à une certaine coord avec un nombre
  // correspondant au nombre d'events situés à cet emplacement
  static Marker createMarkerFromCoordinates(
      List<double> coords, int number, Color color, String idComposante, BuildContext context, Map<String, dynamic> jsonData) {
    return Marker(
      point: LatLng(coords[0], coords[1]),
      child: GestureDetector(
        onTap: () => showDialog(
            context: context,
            builder: (BuildContext context) {
              return DialogDetailEvent(color: color, coords: coords, nbEvents: number, idComposante: idComposante, jsonData: jsonData);
            }),
        child: Stack(
          children: [
            Icon(
              Icons.location_on,
              color: color,
              size: 40,
            ),
            Positioned(
              right: 1.6,
              child: Container(
                padding: const EdgeInsets.all(4.0),
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                ),
                child: Text(
                  number.toString(),
                  style: const TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // retourne le batiment correspondant à son id
  static BatimentModel getBatimentById(int id, Map<String, dynamic> jsonData) {
    for (var i = 0; i < jsonData['batiments'].length; i++) {
      if (jsonData['batiments'][i]['id'] == id) {
        return BatimentModel.fromJson(jsonData['batiments'][i]);
      }
    }
    throw Exception('Batiment inconnu en BDD');
  }

  // retourne la latitude d'un Event
  static double getLat(EventModel event, Map<String, dynamic> jsonData) {
    return double.parse(
        getBatimentById(int.parse(event.where['id']), jsonData).lat);
  }

  // retourne la longitude d'un Event
  static double getLng(EventModel event, Map<String, dynamic> jsonData) {
    return double.parse(
        getBatimentById(int.parse(event.where['id']), jsonData).lng);
  }

  // retourne la moyenne des latitudes pour connaitre positionnement du initialCenter
  static double getMoyLat(
      List<EventModel> list, Map<String, dynamic> jsonData) {
    double res = 0.0;
    for (EventModel event in list) {
      res += getLat(event, jsonData);
    }
    return res / list.length;
  }

  // retourne la moyenne des longitudes pour connaitre positionnement du initialCenter
  static double getMoyLng(
      List<EventModel> list, Map<String, dynamic> jsonData) {
    double res = 0.0;
    for (EventModel event in list) {
      res += getLng(event, jsonData);
    }
    return res / list.length;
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
  static Widget hasImages(String elementType, List<dynamic> images,
      double width, double height, double rondeur) {
    // Pour les composantes qui n'ont pas d'images
    if (images.isEmpty && elementType == 'composante') {
      return ClipRRect(
        borderRadius: BorderRadius.circular(8.0),
        child: Image.asset(
          'assets/images/default_component.jpg',
          width: width,
          height: height,
          fit: BoxFit.cover,
        ),
      );
    }

    // Pour les évènements qui n'ont pas d'images
    if (images.isEmpty && elementType == 'event') {
      return ClipRRect(
        borderRadius: BorderRadius.circular(rondeur),
        child: Image.asset(
          'assets/images/default_event.jpg',
          width: width,
          height: height,
          fit: BoxFit.cover,
        ),
      );
    }

    // Si l'élément est une composante alors on retourne une image carrée avec bords arrondis
    if (elementType == 'composante') {
      return ClipRRect(
        borderRadius: BorderRadius.circular(8.0),
        child: Image.memory(
          base64Decode(getCleanImage(images[0])), // Décoder l'image en base64
          width: width,
          height: height,
          fit: BoxFit.cover,
        ),
      );
    }

    // Sinon c'est un évènement et on retourne une image ronde
    if (elementType == 'event') {
      return ClipRRect(
        borderRadius: BorderRadius.circular(rondeur),
        child: Image.memory(
          base64Decode(getCleanImage(images[0])), // Décoder l'image en base64
          width: width,
          height: height,
          fit: BoxFit.cover,
        ),
      );
    }

    // Cas de base : afficher le logo de l'université d'Orléans
    return ClipRRect(
      borderRadius: BorderRadius.circular(rondeur),
      child: Image.asset(
        'assets/images/logo_univ_orleans.jpg',
        width: width,
        height: height,
        fit: BoxFit.cover,
      ),
    );
  }

  // Fonction permettant d'afficher l'état d'un évènement (date / En cours / Terminé)
  static Widget getEventStatus(
      List<dynamic> timeList, String alignement, double size) {
    // Boucler sur toutes les dates de l'évènement
    for (int i = 0; i < timeList.length; i++) {
      // Récupérer la date de début et la date de fin de chaque évènement
      DateTime now = DateTime.now();
      DateTime dateDebut = DateTime.parse(timeList[i]['from']);
      DateTime dateFin = DateTime.parse(timeList[i]['to']);

      // Afficher un évènement en cours
      if (DateTime.utc(now.year, now.month, now.day, now.hour, now.minute).isAfter(dateDebut) &&
          DateTime.utc(now.year, now.month, now.day, now.hour, now.minute).isBefore(dateFin)) {
        return Text(
          'En cours',
          textAlign: alignement == 'center' ? TextAlign.center : TextAlign.left,
          style: TextStyle(fontSize: size, color: AppColors.orangeEtat),
        );
      }

      // Afficher un évènement à venir
      if (DateTime.utc(now.year, now.month, now.day, now.hour, now.minute).isBefore(dateDebut)) {
        return Text(
          //formatDate(dateDebut.toString()),
          'Le ${dateDebut.day}/${dateDebut.month}/${dateDebut.year} à ${dateDebut.hour} h ${dateDebut.minute}',
          textAlign: alignement == 'center' ? TextAlign.center : TextAlign.left,
          style: TextStyle(fontSize: size, color: AppColors.bleuOrleans),
        );
      }
    }

    // Sinon afficher un évènement terminé
    return Text(
      'Terminé',
      textAlign: alignement == 'center' ? TextAlign.center : TextAlign.left,
      style: TextStyle(fontSize: size, color: AppColors.rougeEtat),
    );
  }

  // retourne une date d'un event (si elle existe) qui commence après l'heure actuelle
  static List<dynamic> getHorairesAVenirIfExist(EventModel event) {
    List<dynamic> timeList = event.time;
    List<dynamic> res = [];
    DateTime now = DateTime.now();

    for (int i = 0; i < timeList.length; i++) {
      // Récupérer la date de début et la date de fin
      DateTime dateDebut = DateTime.parse(timeList[i]['from']);

      // si une date commence après l'heure actuelle
      if (DateTime.utc(now.year, now.month, now.day, now.hour, now.minute).isBefore(dateDebut)) {
        // on retourne cette date (une seule suffit)
        res.add(timeList[i]);
        return res;
      }
    }
    // aucune date commence après l'heure actuelle
    return res;
  }

  // Fonction pour parser les composants du JSON
  static List<ComposanteModel> parseListOfComposants(Map<String, dynamic> jsonData) {
    List<ComposanteModel> composants = [];

    if (jsonData.containsKey('composantes')) {
      for (var composant in jsonData['composantes']) {
        composants.add(ComposanteModel.fromJson(composant));
      }
    }

    return composants;
  }

  // retourne un composant à partir de son id
  static ComposanteModel getComposanteById(int id, Map<String, dynamic> jsonData) {
    if (jsonData.containsKey('composantes')) {
      for (var composant in jsonData['composantes']) {
        if (composant['id'] == id) {
          return ComposanteModel.fromJson(composant);
        }
      }
    }
    throw Exception('Id de composante $id inconnu');
  }

  // Fonction pour parser les événements du JSON
  static List<EventModel> parseListOfEvents(Map<String, dynamic> jsonData) {
    List<EventModel> events = [];

    if (jsonData.containsKey('evenements')) {
      for (var event in jsonData['evenements']) {
        events.add(EventModel.fromJson(event));
      }
    }

    return events;
  }

  // Fonction permettant de vérifier si l'utilisateur a une connexion internet afin d'afficher la map
  static checkInternet(context) async {
    bool result = await InternetConnectionChecker().hasConnection;
    if(result != true) {
      return ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.rougeEtat,

          content: Row(
            children: [
              const Icon(Icons.info, color: Colors.white),
              const SizedBox(width: 5),
              Flexible(
                child: Text('Veuillez vérifier votre connexion Internet pour afficher la carte',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
          duration: Duration(seconds: 5),
        ),
      );
    }
  }
}
