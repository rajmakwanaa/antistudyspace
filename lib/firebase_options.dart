// File generated from google-services.json - Firebase configuration
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show defaultTargetPlatform, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for '
          '${defaultTargetPlatform.name} - run FlutterFire CLI to configure.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyB0j7LhIAu84TShA0owix8zHfyFeQimmrc',
    appId: '1:872483578158:android:3add3f941dda16740e1abf',
    messagingSenderId: '872483578158',
    projectId: 'studyspace-4cd80',
    storageBucket: 'studyspace-4cd80.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyB0j7LhIAu84TShA0owix8zHfyFeQimmrc',
    appId: '1:872483578158:android:3add3f941dda16740e1abf',
    messagingSenderId: '872483578158',
    projectId: 'studyspace-4cd80',
    storageBucket: 'studyspace-4cd80.firebasestorage.app',
    iosBundleId: 'com.studyspace.app',
  );
}
