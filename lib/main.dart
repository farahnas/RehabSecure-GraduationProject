import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';

import 'splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: "AIzaSyDagXUG84USwT-vXnEtOrnii1nRtMOXc0U",
        authDomain: "therapists-2e0b4.firebaseapp.com",
        projectId: "therapists-2e0b4",
        storageBucket: "therapists-2e0b4.firebasestorage.app",
        messagingSenderId: "286412937590",
        appId: "1:286412937590:web:460cfa7867cb39ee458257",
        measurementId: "G-GP2VF7ZEM8",
      ),
    );
  } catch (e) {
    print("Firebase initialization error: $e");
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: SplashScreen(), // هنا بنستدعي الشاشة
    );
  }
}
