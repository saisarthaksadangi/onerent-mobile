import 'dart:collection';
import 'dart:convert';
import 'package:unibooker_classify/core/services/config.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';

import '../../../presentation/screens/user/bottom_bar/home_main.dart';
import '../../../presentation/screens/user/chats/conversation_screen.dart';
import '../../../presentation/widgets/user/user_miscellaneous_project_elements.dart';
import '../../services/http_service.dart';
import '../workspace.dart';

late AndroidNotificationChannel channel;
bool isFlutterLocalNotificationsInitialized = false;
late FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin;
bool isOneSignalListenerAdded = false;
final Set<String> processedNotificationIds = HashSet<String>();
bool markNotificationAsProcessed(String? notificationId) {
  if (notificationId == null) return false;
  if (processedNotificationIds.contains(notificationId)) {
    return false;
  }
  processedNotificationIds.add(notificationId);
  return true;
}

Future<void> setupFlutterNotifications() async {
  if (isFlutterLocalNotificationsInitialized) {
    return;
  }
  channel = const AndroidNotificationChannel(
    'high_importance_channel',
    'High Importance Notifications',
    description: 'This channel is used for important notifications.',
    importance: Importance.high,
  );

  flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();
  await flutterLocalNotificationsPlugin
      .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>()
      ?.createNotificationChannel(channel);
  await FirebaseMessaging.instance.setForegroundNotificationPresentationOptions(
    alert: true,
    badge: true,
    sound: true,
  );
  isFlutterLocalNotificationsInitialized = true;
}

void showFlutterNotificationfromFirebase(RemoteMessage message) async {
  RemoteNotification? notification = message.notification;
  AndroidNotification? android = message.notification?.android;
  if (notification != null && android != null && !kIsWeb) {
    flutterLocalNotificationsPlugin.show(
      notification.hashCode,
      notification.title,
      notification.body,
      NotificationDetails(
        android: AndroidNotificationDetails(
          channel.id,
          channel.name,
          channelDescription: channel.description,
          icon: 'launch_background',
        ),
      ),
    );
  }
}

Future<void> showOneSignalNotification(OSNotification notification) async {
  final AndroidNotificationDetails androidPlatformChannelSpecifics =
      AndroidNotificationDetails(
    channel.id,
    channel.name,
    channelDescription: channel.description,
    importance: Importance.max,
    priority: Priority.high,
    icon: 'launch_background', // Ensure this icon exists in Android resources
  );

  final DarwinNotificationDetails iOSPlatformChannelSpecifics =
      const DarwinNotificationDetails(
    presentAlert: true,
    presentBadge: true,
    presentSound: true,
  );

  final NotificationDetails platformChannelSpecifics = NotificationDetails(
    android: androidPlatformChannelSpecifics,
    iOS: iOSPlatformChannelSpecifics,
  );

  String payloadData = jsonEncode({
    'route': 'desired_route',
    'data': notification.additionalData,
  });

  try {
    await flutterLocalNotificationsPlugin.show(
      notification.hashCode,
      notification.title,
      notification.body,
      platformChannelSpecifics,
      payload: payloadData,
    );
  } catch (e) {
    
  }
}



Future<void> firebaseMessagingHandler(RemoteMessage message) async {
  if (message.messageId != null) {
    _handleMessage(message);
  }
}

void _handleMessage(RemoteMessage message) {
  dynamic messageKeyData = message.data['message_key'];
  if (messageKeyData is String) {
    try {
      messageKeyData = jsonDecode(messageKeyData);
    } catch (e) {
      return;
    }
  }
  if (messageKeyData is Map<String, dynamic>) {
    // 
  }
}

Future<void> setupOneSignal() async {
  OneSignal.initialize(Config.oneSiginalAppId);
  OneSignal.Notifications.requestPermission(true);
  await getFCMTokenInitialToSetThedata();
  await fetchPlayerId();
}

Future<void> getFCMTokenInitialToSetThedata() async {
  try {
    var fcmToken = await FirebaseMessaging.instance.getToken();
    if (fcmToken != null) {
      await OneSignal.login(fcmToken);
      await addTagWithKey(fcmToken);
      await fetchPlayerId();
    }
  } catch (error) {
    //
  }
}

Future<void> getFCMToken() async {
  try {
    var fcmToken = await FirebaseMessaging.instance.getToken();
    if (fcmToken != null) {
      await httpPost(
        Config.fcmUpdate,
        {"fcm": fcmToken, "player_id": oneSignalPlayerId},
      );

      await OneSignal.login(fcmToken);
      await addTagWithKey(fcmToken);
      await fetchPlayerId();
    }
  } catch (error) {}
}

Future<void> addTagWithKey(String token) async {
  await OneSignal.User.addTagWithKey("FCMToken", token);
}

Future<void> fetchPlayerId() async {
  try {
    oneSignalPlayerId = await OneSignal.User.pushSubscription.id;
    oneSignalToken = await OneSignal.User.pushSubscription.token;
    oneSignalOptedIn = await OneSignal.User.pushSubscription.optedIn;
    if (oneSignalPlayerId != null) {
      // add set the notification
    } else {}
  } catch (error) {}
}

Future<void> showNotification(context) async {
  FirebaseMessaging.onMessage.listen((RemoteMessage event) async {
    if (!isChatOpen) {
      showFlutterNotificationfromFirebase(event);
    }
  });
  FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {});
  await setupFlutterNotifications();
  if (!isOneSignalListenerAdded) {
    OneSignal.Notifications.addForegroundWillDisplayListener((event) {
      if (markNotificationAsProcessed(event.notification.notificationId)) {
        if (!isChatOpen) {
          showOneSignalNotification(event.notification);
        }
      }
      event.preventDefault();
    });
    isOneSignalListenerAdded = true; // Mark the listener as added
  }

  OneSignal.Notifications.addClickListener((event) {
    if (markNotificationAsProcessed(event.notification.notificationId)) {
      handleNotificationClick(event.notification.additionalData!['route'],
          event.notification.additionalData);
    }
  });
}

void handleNotificationClick(String? route, var data) {
  if (token.isEmpty) {
    showErrorToastMessage("Please Login first");

    return;
  }
  if (route != null) {
    //for chat routing==========
    if (route == "inbox") {
      navigatorKey.currentState!.push(MaterialPageRoute(
          builder: (context) => ConversationScreen(
                // itemidId: data!["itemId"],
                bookingId: data!["bookingId"],
                title: data!["title"],
                image: data!["image"],
                from: data!["from"],
                senderId: data!["senderId"],
                reciverId: data!["receiverId"] == userId.toString()
                    ? data!["senderId"]
                    : data!["receiverId"],
                playerId: data!["playerId2"],
                conversationId: data!["conversationId"],
                bookingStatus: data!["status"],
              )));
    }
    // userEnd notification routing================
    if (data!["vendorNotification"] == 0) {
      // for booking or cancelled====
      if (route == "booking") {
        navigatorKey.currentState!.push(MaterialPageRoute(
            builder: (context) => const HomeMain(initialIndex: 2)));

        if (data!["status"] == "Declined" || data!["status"] == "Cancelled") {
        } else if ((data!["status"] == "Pending" ||
            data!["status"] == "Confirmed")) {
       
        }
      } else if (route == "review") {
        navigatorKey.currentState!.push(MaterialPageRoute(
            builder: (context) => const HomeMain(initialIndex: 2)));
      }
    }
  }
}

Future<void> initializeNotifications() async {
  flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

  const AndroidInitializationSettings initializationSettingsAndroid =
      AndroidInitializationSettings('launch_background');

  const DarwinInitializationSettings initializationSettingsDarwin =
      DarwinInitializationSettings(
    requestAlertPermission: true,
    requestBadgePermission: true,
    requestSoundPermission: true,
  );

  const InitializationSettings initializationSettings = InitializationSettings(
    android: initializationSettingsAndroid,
    iOS: initializationSettingsDarwin,
  );

  await flutterLocalNotificationsPlugin.initialize(
    initializationSettings,
    onDidReceiveNotificationResponse:
        (NotificationResponse notificationResponse) async {
      if (notificationResponse.payload != null) {
        try {
          final Map<String, dynamic> data =
              jsonDecode(notificationResponse.payload!);
          handleNotificationClick(data["route"], data);
        } catch (e) {
         
        }
      }
    },
  );
}
