import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:habbit_tracker/views/splash_screen.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (kIsWeb) {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } else {
    await Firebase.initializeApp();
  }

  runApp(const HabbitTracker());
}

class HabbitTracker extends StatelessWidget {
  const HabbitTracker({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Habbit Tracker',
      debugShowCheckedModeBanner: false,
      home: SplashScreen(),
    );
  }
}
