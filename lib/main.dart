import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:firebase_messaging/firebase_messaging.dart';
import 'services/favourite_service.dart';
import 'screens/categories_srceen.dart';
import 'screens/meal_screen.dart';
import 'screens/meal_screen_details.dart';
import 'screens/profile.dart';
import 'screens/register.dart';

final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
FlutterLocalNotificationsPlugin();

Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  print("BACKGROUND MESSAGE: ${message.notification?.title}");
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await FavoritesService.loadFavorites();

  tz.initializeTimeZones();

  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  const AndroidInitializationSettings androidInitSettings =
  AndroidInitializationSettings('@mipmap/ic_launcher');

  const InitializationSettings initSettings =
  InitializationSettings(android: androidInitSettings);

  await flutterLocalNotificationsPlugin.initialize(initSettings);

  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});
  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  String? fcmToken;

  @override
  void initState() {
    super.initState();
    requestPermission();
    setupForegroundListener();
    getToken();
  }

  Future<void> requestPermission() async {
    NotificationSettings settings =
    await FirebaseMessaging.instance.requestPermission(
      alert: true,
      sound: true,
      badge: true,
    );

    print("AUTH STATUS: ${settings.authorizationStatus}");
  }

  void setupForegroundListener() {
    FirebaseMessaging.onMessage.listen((message) {
      print("FOREGROUND MESSAGE: ${message.notification?.title}");
      final notification = message.notification;
      final android = message.notification?.android;

      if (notification != null && android != null) {
        showPopup(notification.title ?? "Title", notification.body ?? "Body");
      }
    });
  }

  void getToken() async {
    fcmToken = await FirebaseMessaging.instance.getToken();
    print("FCM TOKEN: $fcmToken");
  }

  Future<void> showPopup(String title, String body) async {
    const androidDetails = AndroidNotificationDetails(
      'high_channel',
      'High Priority',
      importance: Importance.max,
      priority: Priority.high,
    );

    const details = NotificationDetails(android: androidDetails);

    await flutterLocalNotificationsPlugin.show(
      1,
      title,
      body,
      details,
    );
  }

  Future<void> scheduleNotification() async {
    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        'schedule_channel',
        'Scheduled',
        importance: Importance.max,
        priority: Priority.high,
      ),
    );

    await flutterLocalNotificationsPlugin.zonedSchedule(
      2,
      "Test Notification",
      "Every 5 seconds",
      tz.TZDateTime.now(tz.local).add(const Duration(seconds: 5)),
      details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
    );

    print("Notification");
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Recipes App',
      theme: ThemeData(primarySwatch: Colors.teal),
      initialRoute: "/",
      routes: {
        "/": (context) => const RegisterPage(),
        "/home": (context) => const CategoriesScreen(),
        MealsScreen.routeName: (ctx) => const CategoriesScreen(),
        MealDetailScreen.routeName: (ctx) => const CategoriesScreen(),
        "/profile": (context) => ProfilePage(),
      },
      builder: (context, child) {
        return Stack(
          children: [
            child!,
            //Positioned(
             // bottom: 20,
             // right: 20,
             // child: FloatingActionButton(
               // onPressed: () {
                 // scheduleNotification();
                 // showPopup("Notification",
                 //     "Recipes App");
               // },
              //  child: const Icon(Icons.notifications),
             // ),
           // ),
          ],
        );
      },
    );
  }
}
