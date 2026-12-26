// Firebase options for project `laptrinhmobile-4da86`.
// Configured for both Web and Android (matching android/app/google-services.json).
// Run `flutterfire configure --project=laptrinhmobile-4da86` if you add iOS/desktop.
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        throw UnsupportedError(
          'Chưa có cấu hình Firebase iOS. Hãy chạy '
          '"flutterfire configure --project=laptrinhmobile-4da86".',
        );
      default:
        throw UnsupportedError(
          'Nền tảng hiện tại chưa được cấu hình FirebaseOptions.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyAJ2amiVlVLmrKEVstCHZrS1c8c15U_Ujo',
    appId: '1:944870149278:web:bf1b1b710fdd9ecc707f8f',
    messagingSenderId: '944870149278',
    projectId: 'laptrinhmobile-4da86',
    authDomain: 'laptrinhmobile-4da86.firebaseapp.com',
    databaseURL: 'https://laptrinhmobile-4da86-default-rtdb.firebaseio.com',
    storageBucket: 'laptrinhmobile-4da86.firebasestorage.app',
    measurementId: 'G-EP7BHBQDR7',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBvjZLE8AFOI50T7CYOjGWAJd5pUL2kspw',
    appId: '1:944870149278:android:b47604df548a7734707f8f',
    messagingSenderId: '944870149278',
    projectId: 'laptrinhmobile-4da86',
    databaseURL: 'https://laptrinhmobile-4da86-default-rtdb.firebaseio.com',
    storageBucket: 'laptrinhmobile-4da86.firebasestorage.app',
  );
}
