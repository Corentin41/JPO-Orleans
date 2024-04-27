import 'package:flutter/cupertino.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:rxdart/rxdart.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import 'main.dart';

class NotificationService {

  // Liste qui va contenir les notifications en attente (pour un évènement donné)
  List<String> pendingNotifs = [];

  /// Pouvoir cliquer sur la notification
  static final FlutterLocalNotificationsPlugin notificationsPlugin = FlutterLocalNotificationsPlugin();
  static final onClickNotification = BehaviorSubject<String>();

  /// Lors du click sur la notif
  static void onNotificationTap(NotificationResponse notificationResponse) {
    onClickNotification.add(notificationResponse.payload!);
  }

  static Future initNotification() async {
    /// Logo affiché dans la notification (pour Android seulement)
    AndroidInitializationSettings initializationSettingsAndroid = const AndroidInitializationSettings('@mipmap/ic_launcher');

    /// Paramètres pour les notifications sur IOS
    var initializationSettingsIOS = DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
        onDidReceiveLocalNotification: (int id, String? title, String? body, String? payload) async {});

    /// Initialisation des notifications pour Android et IOS
    var initializationSettings = InitializationSettings(
        android: initializationSettingsAndroid,
        iOS: initializationSettingsIOS
    );

    ///
    await notificationsPlugin.initialize(initializationSettings,
        onDidReceiveNotificationResponse:
            (NotificationResponse notificationResponse) async {}
    );

    /// Demander les permissions pour recevoir les notifications sur Android
    notificationsPlugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()?.requestPermission();

    /// Demander les permissions pour recevoir les notifications sur IOS
    notificationsPlugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>()?.requestPermissions(
      alert: true,
      badge: true,
      sound: true,
    );

    /// Init des notifs
    notificationsPlugin.initialize(
        initializationSettings,
        onDidReceiveNotificationResponse: onNotificationTap,
        onDidReceiveBackgroundNotificationResponse: onNotificationTap
    );
  }


  /// Détail d'une notification
  notificationDetails() {
    return const NotificationDetails(
        android: AndroidNotificationDetails('channelId', 'channelName',
            importance: Importance.max),
        iOS: DarwinNotificationDetails());
  }


  /// Programmer une notification
  Future scheduleNotification(
      {required int notifID,
        required String eventID,
        String? title,
        String? body,
        String? payLoad,
        required DateTime scheduledNotificationDateTime}) async {

    // Récupérer la date du jour
    DateTime now = DateTime.now();

    // Date d'apparition de la notificiation
    tz.TZDateTime scheduledDate = tz.TZDateTime.from(scheduledNotificationDateTime, tz.local);

    // Afficher la notification 5 minutes avant le début de l'évènement
    var dateAlert = scheduledDate.add(Duration(minutes: -5));

    // Faire une différence entre la date actuelle et la date de l'évènement
    final nowTime = DateTime.utc(now.year, now.month, now.day, now.hour, now.minute, now.second);
    final alertTime = DateTime.utc(dateAlert.year, dateAlert.month, dateAlert.day, dateAlert.hour, dateAlert.minute, dateAlert.second);
    final difference = alertTime.difference(nowTime);

    // Si l'utilisateur ajoute un évènement en favoris 5min avant le début de l'évènement
    if (difference.isNegative) {
      // Programmer la notification
      return notificationsPlugin.zonedSchedule(
          notifID,
          title,
          body,
          // A la date actuelle on ajoute un délai de 1 seconde (pour avoir une notif instanée)
          tz.TZDateTime.from(DateTime.now().add(Duration(seconds: 1)), tz.local),
          // Appel à la fonction notificationDetails()
          await notificationDetails(),
          androidAllowWhileIdle: true,
          uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
          payload: payLoad
      );
    }

    // Sinon programmer la notification pour arriver 5min avant l'évènement
    return notificationsPlugin.zonedSchedule(
        notifID,
        title,
        body,
        // A la date actuelle on ajoute la différence entre date actuelle et date début event
        tz.TZDateTime.from(DateTime.now().add(difference), tz.local),
        // Appel à la fonction notificationDetails()
        await notificationDetails(),
        androidAllowWhileIdle: true,
        uiLocalNotificationDateInterpretation:
        UILocalNotificationDateInterpretation.absoluteTime,
        payload: payLoad
    );
  }


  /// Récupérer la liste des notifications en attente d'un évènement
  Future<List<String>> getPendingNotifs(String eventID) async {
    final prefs = await SharedPreferences.getInstance();
    pendingNotifs = prefs.getStringList(eventID) ?? [];
    return pendingNotifs;
  }


  /// Sauvegarder la liste des notifications en attente d'un évènement
  Future<void> savePendingNotifs(String eventID) async {
    // Récupérer toutes les notifications en attente
    final List<PendingNotificationRequest> pendingNotificationRequests = await flutterLocalNotificationsPlugin.pendingNotificationRequests();

    // Sauvegarder la liste des ID des notifications avec comme clé l'ID de l'évent
    final prefs = await SharedPreferences.getInstance();
    for (int i = 0; i < pendingNotificationRequests.length; i++) {
      // Comparer l'id de la notif avec l'event id pour garder seulement les notifications qui sont en lien avec l'event
      if (pendingNotificationRequests[i].id.toString().substring(0,3) == eventID.substring(0,3)) {
        pendingNotifs.add(pendingNotificationRequests[i].id.toString());
      }
    }
    prefs.setStringList(eventID, pendingNotifs);
  }


  /// Annuler une notification
  Future cancel(String eventID) async {
    // Récupérer les notifs en attente pour cet évènement
    await getPendingNotifs(eventID);

    // Convertir les valeurs de la liste en int pour pouvoir cancel les notifs
    List<int> pendingNotifsID = pendingNotifs.map((i) => int.parse(i)).toList();

    // Annuler chaque notification
    for (int i = 0; i < pendingNotifsID.length; i++) {
      // Si les 3 premiers chiffres de la notifID correspondent à l'ID de l'évent alors on peut annuler la notif
      if (pendingNotifsID[i].toString().substring(0,3) == eventID.substring(0,3)) {
        await notificationsPlugin.cancel(pendingNotifsID[i]);
      }
    }
    // Sauvegarder en SharedPrefs l'annulation des notifs
    pendingNotifs = [];
    await savePendingNotifs(eventID);
  }


  /// Annuler toutes les notifications de l'application
  static Future cancelAll() async {
    await notificationsPlugin.cancelAll();
  }

}
