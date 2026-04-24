
import 'package:final_project_user/firebase_options.dart';
import 'package:final_project_user/modules/drawer/gemini/gemini_view.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_gemini/flutter_gemini.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:permission_handler/permission_handler.dart';

import 'app/app.dart';
import 'theme/theme_cubit.dart';
import 'utils/bloc_observer.dart';
import 'utils/constants.dart';
import 'utils/helpers/cache_helper.dart';
import 'utils/helpers/dio_helper.dart';
import 'utils/helpers/dio_helper2.dart';

String mytoken = 'UNKNOWN';

// ⚙️ إعداد الإشعارات المحلية
final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();

  const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
    'default_channel',
    'General Notifications',
    importance: Importance.max,
    priority: Priority.high,
    showWhen: true,
  );
  const NotificationDetails platformDetails =
      NotificationDetails(android: androidDetails);



  final title = message.data['title_ar'] ?? 'بدون عنوان';
  final body = message.data['body_ar'] ?? 'بدون محتوى';

  await flutterLocalNotificationsPlugin.show(0, title, body, platformDetails);

  print('📥 [خلفية] Title: $title');
  print('📥 [خلفية] Body: $body');
  print('📦 Data: ${message.data}');
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // // تسجيل معالج إشعارات الخلفية
  // FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  // // طلب صلاحية الإشعارات 
  // await Permission.notification.request();

  // // إعداد الإشعارات المحلية
  // const AndroidInitializationSettings androidInitSettings =
  //     AndroidInitializationSettings('@mipmap/ic_launcher');
  // const InitializationSettings initSettings =
  //     InitializationSettings(android: androidInitSettings);
  // await flutterLocalNotificationsPlugin.initialize(initSettings);

  // // طلب صلاحية Firebase Messaging
  // final NotificationSettings settings =
  //     await FirebaseMessaging.instance.requestPermission();
  // print('📛 Notification permission status: ${settings.authorizationStatus}');

  // mytoken = (await FirebaseMessaging.instance.getToken()) ?? 'UNKNOWN';
  // print("📲 FCM Token: $mytoken");

  // await FirebaseMessaging.instance.subscribeToTopic("allusers");

  // // استقبال إشعار أثناء استخدام التطبيق
  // FirebaseMessaging.onMessage.listen((RemoteMessage message) {
  //   print('✅ استلمنا إشعار أثناء فتح التطبيق');

  //   final title = message.notification?.title ?? message.data['title_ar'] ?? 'بدون عنوان';
  //   final body = message.notification?.body ?? message.data['body_ar'] ?? 'بدون محتوى';

  //   // Toast
  //   Fluttertoast.showToast(
  //     msg: "$title\n$body",
  //     toastLength: Toast.LENGTH_LONG,
  //     gravity: ToastGravity.TOP,
  //   );

  //   // إشعار محلي
  //   flutterLocalNotificationsPlugin.show(
  //     0,
  //     title,
  //     body,
  //     const NotificationDetails(
  //       android: AndroidNotificationDetails(
  //         'default_channel',
  //         'General Notifications',
  //         importance: Importance.max,
  //         priority: Priority.high,
  //         showWhen: true,
  //       ),
  //     ),
  //   );
  // });

  // // تم فتح التطبيق من الإشعار
  // FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
  //   print('📲 تم فتح التطبيق من إشعار بالخلفية');
  //   print('📦 Data: ${message.data}');
  // });

  // // تشغيل التطبيق من إشعار وهو مغلق
  // FirebaseMessaging.instance.getInitialMessage().then((message) {
  //   if (message != null) {
  //     print('🚀 تم تشغيل التطبيق من إشعار مغلق');
  //     print('📦 Data: ${message.data}');
  //   }
  // });

  // باقي التهيئة
  Gemini.init(apiKey: GEMINI_API_KEY);
  Bloc.observer = MyBlocObserver();
  DioHelper.init();
  DioHelper2.init();
  await CacheHelper.init();

  token = CacheHelper.getData(key: 'token');
  onBoardingSkipped = CacheHelper.getData(key: 'onBoarding');

  final themeCubit = ThemeCubit();
  await themeCubit.setsInitialTheme();

  runApp(
    BlocProvider<ThemeCubit>(
      create: (_) => themeCubit,
      child: MyApp(),
    ),
  );
}
