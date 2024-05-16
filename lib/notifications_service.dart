import 'package:flutter/cupertino.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:rxdart/rxdart.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import 'main.dart';

class NotificationService {

  /// Pouvoir cliquer sur la notification
  static final FlutterLocalNotificationsPlugin notificationsPlugin = FlutterLocalNotificationsPlugin();
  static final onClickNotification = BehaviorSubject<String>();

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

    /// Demander les permissions pour recevoir les notifications sur Android
    notificationsPlugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()?.requestPermission();

    /// Demander les permissions pour recevoir les notifications sur IOS
    notificationsPlugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>()?.requestPermissions(
      alert: true,
      badge: true,
      sound: true,
    );

    /// Pour rendre les notifications cliquables
    // Si l'application a été fermée
    final NotificationAppLaunchDetails? notificationAppLaunchDetails = await notificationsPlugin.getNotificationAppLaunchDetails();
    if (notificationAppLaunchDetails != null && notificationAppLaunchDetails.didNotificationLaunchApp) {
      // Ajouter dans la réponse le payload (eventID pour rediriger vers la page de l'évent)
      onClickNotification.add(notificationAppLaunchDetails.notificationResponse!.payload.toString());
    }
    // Sinon
    await flutterLocalNotificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse notificationResponse) async {
        // Ajouter dans la réponse le payload (eventID pour rediriger vers la page de l'évent)
        onClickNotification.add(notificationResponse.payload!);
      },
    );
  }


  /// Détail d'une notification
  notificationDetails() {
    return const NotificationDetails(
        android: AndroidNotificationDetails('channelId', 'channelName', importance: Importance.max),
        iOS: DarwinNotificationDetails()
    );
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



  /// Annuler les notifications liées à un évènement
  Future cancel(String eventID) async {
    // Récupérer toutes les notifications en attente
    final List<PendingNotificationRequest> pendingNotificationRequests = await flutterLocalNotificationsPlugin.pendingNotificationRequests();

    // Récupérer l'ID de chaque notification
    for (int i = 0; i < pendingNotificationRequests.length; i++) {
      // Si les 3 premiers chiffres de la notifID correspondent à l'ID de l'évent alors on peut annuler la notif
      if (pendingNotificationRequests[i].id.toString().substring(0,3) == eventID.substring(0,3)) {
        await notificationsPlugin.cancel(pendingNotificationRequests[i].id);
      }
    }
  }
}
