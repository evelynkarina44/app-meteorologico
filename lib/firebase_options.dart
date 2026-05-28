import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }

    throw UnsupportedError(
      'Platform não suportada.',
    );
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey:  "AIzaSyAW16qtBod-YTkVJUclni03p1QXPrtdYjc",
    appId: "1:37066879946:web:864ce17f1c27cc3d301533",
    messagingSenderId: "37066879946",
    projectId: "climaapp-62f75",
    authDomain: "climaapp-62f75.firebaseapp.com",
    storageBucket: "climaapp-62f75.firebasestorage.app",
  );
}