import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        return macos;
      case TargetPlatform.windows:
        return windows;
      case TargetPlatform.linux:
      default:
        throw UnsupportedError(
          'Firebase configuration is missing for ${defaultTargetPlatform.name}. '
          'Run flutterfire configure.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAu8WSJCYcVeTcThSo8usWH8GaPfuwE7hA',
    appId: '1:745006783742:android:85008ee6289d2e0d6dd9af',
    messagingSenderId: '745006783742',
    projectId: 'skillswap-75ae4',
    storageBucket: 'skillswap-75ae4.firebasestorage.app',
  );
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyDYmH4bv7t6AbEXi2_bdvaPK_ZFLogLRTM',
    appId: '1:745006783742:ios:34910f60c2d4a2b26dd9af',
    messagingSenderId: '745006783742',
    projectId: 'skillswap-75ae4',
    storageBucket: 'skillswap-75ae4.firebasestorage.app',
    iosBundleId: 'com.skillswap.skillswap',
  );
  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyDYmH4bv7t6AbEXi2_bdvaPK_ZFLogLRTM',
    appId: '1:745006783742:ios:34910f60c2d4a2b26dd9af',
    messagingSenderId: '745006783742',
    projectId: 'skillswap-75ae4',
    storageBucket: 'skillswap-75ae4.firebasestorage.app',
    iosBundleId: 'com.skillswap.skillswap',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyB1Zo7MxTnO_9DE5zNnnAiizs7Vy9B_NO4',
    appId: '1:745006783742:web:7dbbfb0657e1c9a76dd9af',
    messagingSenderId: '745006783742',
    projectId: 'skillswap-75ae4',
    authDomain: 'skillswap-75ae4.firebaseapp.com',
    storageBucket: 'skillswap-75ae4.firebasestorage.app',
    measurementId: 'G-5Q4R69ZKBM',
  );
  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyB1Zo7MxTnO_9DE5zNnnAiizs7Vy9B_NO4',
    appId: '1:745006783742:web:60292f8d6950b6166dd9af',
    messagingSenderId: '745006783742',
    projectId: 'skillswap-75ae4',
    authDomain: 'skillswap-75ae4.firebaseapp.com',
    storageBucket: 'skillswap-75ae4.firebasestorage.app',
    measurementId: 'G-7BWZ2E7L74',
  );
}
