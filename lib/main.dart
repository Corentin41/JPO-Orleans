import 'package:app_jpo_orleans/Models/favorites_provider.dart';
import 'package:app_jpo_orleans/accueil.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'dart:async';
import 'package:app_jpo_orleans/load_json.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:provider/provider.dart';
import 'package:rxdart/rxdart.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'Evenement/event.dart';
import 'Models/composanteModel.dart';
import 'Models/eventModel.dart';
import 'notifications_service.dart';

// Pour cliquer sur les notifications et être redirigé vers la bonne page
final navigatorKey = GlobalKey<NavigatorState>();
FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Pour initialiser les notifications
  await NotificationService.initNotification();
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => MyAppState();
}

class MyAppState extends State<MyApp> {

  // Charger les données du JSON
  late Map<String, dynamic> jsonData = {}; // Map pour stocker les données du JSON

  // Variables qui contiendront les infos liées à l'évent en lien avec la notification
  late EventModel event;
  late ComposanteModel composante;

  // Lors du click sur la notification
  listenToNotifications() {
    // Récupérer l'id de l'évent pour lequel on a envoyé une notification
    NotificationService.onClickNotification.stream.listen((eventID) {
      // Récupérer les données liées à cet évènement
      LoadJson().loadJsonAsset().then((value) {
        // Stocker les données du JSON dans jsonData
        jsonData = value;
        // Pour chaque évènements dans le JSON vérifier s'il contient l'ID de notre évent en favoris
        var eventJSON = jsonData['evenements'].firstWhere((event) => event['id'] == int.parse(eventID), orElse: () => null);
        event = EventModel.fromJson(eventJSON);
        // Pour chaque composante dans le JSON récupérer la composante liée à notre évent
        var composanteJson = jsonData['composantes'].firstWhere((composante) => composante['id'] == int.parse(event.composante), orElse: () => null);
        composante = ComposanteModel.fromJson(composanteJson);

        // Rediriger vers la page de l'évènement
        navigatorKey.currentState?.pushNamed(
            '/event',
            arguments: null
        );
      });
    });
  }

  @override
  void initState() {
    super.initState();
    // Récupérer le timezone du device pour programmer les notifications
    tz.initializeTimeZones();
    // Appel à la fonction d'écoute des notifications
    listenToNotifications();

    LoadJson().loadJsonAsset().then((value) { // Charger les données du JSON
      setState(() {
        jsonData = value; // Stocker les données du JSON dans jsonData
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider( // Utiliser ChangeNotifierProvider pour gérer les favoris
      create: (context) => FavoritesProvider(), // Créer une instance de FavoritesProvider
      child: MaterialApp(
        navigatorKey: navigatorKey,
        debugShowCheckedModeBanner: false,
        // Générer différentes routes (pour le click sur les notifications)
        onGenerateRoute: (route) {
          switch(route.name) {
            // Rediriger vers la page de l'évènements lors du click sur la notification
            case '/event':
              return MaterialPageRoute(
                  builder: (context) {
                    return Evenement(event: event, composante: composante, jsonData: jsonData);
                  }
              );
            // Par défaut on redirige vers la page d'accueil de l'application
            default:
              return MaterialPageRoute(
                  builder: (context) {
                    return AccueilScreen(jsonData: jsonData);
                  }
              );
          }
        },
      ),
    );
  }
}