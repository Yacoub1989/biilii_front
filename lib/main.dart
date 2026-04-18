import 'package:flutter/material.dart';
import 'app.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'firebase_options.dart';
import 'services/notification_service.dart';

/*Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 🔥 Initialisation Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // 🔥 Récupérer le token FCM
  String? token = await FirebaseMessaging.instance.getToken();
  print("🔥 FCM TOKEN = $token");

   await NotificationService.init();

  runApp(const SouqMrApp());
}
*/




Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  print('📩 Message reçu en background: ${message.messageId}');
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  await NotificationService.init();

  //runApp(const MyApp());
  runApp(const SouqMrApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Biilii',
      debugShowCheckedModeBanner: false,
      home: const Scaffold(
        body: Center(child: Text('Accueil')),
      ),
    );
  }
}


/* void main() {
  runApp(const SouqMrApp());
}
*/
