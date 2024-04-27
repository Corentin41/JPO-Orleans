import 'package:app_jpo_orleans/Models/favorites_provider.dart';
import 'package:app_jpo_orleans/accueil.dart';
import 'package:flutter/material.dart';
import 'dart:async';
import 'package:app_jpo_orleans/load_json.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:provider/provider.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'Evenement/event.dart';
import 'Models/composanteModel.dart';
import 'Models/eventModel.dart';
import 'notifications_service.dart';

final navigatorKey = GlobalKey<NavigatorState>();
FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

Future<void> main() async {
  // Init les notifications
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService.initNotification();

  // Lorsque l'utilisateur demande les détails d'une notification
  var initialNotification = await flutterLocalNotificationsPlugin.getNotificationAppLaunchDetails();
  if (initialNotification?.didNotificationLaunchApp == true) {
    Future.delayed(Duration(seconds: 1), () {
      // Lorsqu'on clique sur la notification on redirige vers la route /event
      navigatorKey.currentState?.pushNamed(
          '/event',
          arguments: initialNotification?.notificationResponse?.payload
      );
    });
  }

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

  late List<String> favorites = [];
  late EventModel event;
  late ComposanteModel composante;


  // Vérifier si une notification a été cliquée ou non
  listenToNotifications() {
    NotificationService.onClickNotification.stream.listen((event) {
      Navigator.pushNamed(context, '/event', arguments: event);
    });
  }

  @override
  void initState() {
    // Pour le timezone
    tz.initializeTimeZones();
    // Appel à la fonction d'écoute des notifications
    listenToNotifications();


    super.initState();


    LoadJson().loadJsonAsset().then((value) { // Charger les données du JSON
      setState(() {
        // Stocker les données du JSON dans jsonData
        jsonData = value;

        // Récupérer tous les évènements favoris
        FavoritesProvider().getFavorites().then((value) {
          favorites = value;
          // Pour chaque évènement en favoris, récupérer ses informations et sa composante
          for (int index = 0; index < favorites.length; index++) {
            var favoriteID = favorites[index];

            // Pour chaque évènements dans le JSON vérifier s'il contient l'ID de notre évent en favoris
            var eventJSON = jsonData['evenements'].firstWhere((event) => event['id'] == int.parse(favoriteID), orElse: () => null);
            event = EventModel.fromJson(eventJSON);
            // Pour chaque composante dans le JSON récupérer la composante liée à notre évent
            var composanteJson = jsonData['composantes'].firstWhere((composante) => composante['id'] == int.parse(event.composante), orElse: () => null);
            composante = ComposanteModel.fromJson(composanteJson);
          }
        });
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider( // Utiliser ChangeNotifierProvider pour gérer les favoris
      create: (context) => FavoritesProvider(), // Créer une instance de FavoritesProvider
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          body: AccueilScreen(jsonData: jsonData), // Passer les données du JSON à la page d'accueil
        ),

        // Rediriger vers la page de l'évènements lors du click sur la notification
        //initialRoute: '/accueil',
        routes: {
          //'/accueil': (context) => AccueilScreen(jsonData: jsonData),
          '/event': (context) => Evenement(event : event, composante: composante, jsonData: jsonData),
        },
      ),
    );
  }
}