import 'package:flutter/foundation.dart';
import 'package:firebase_core/firebase_core.dart';

Future<bool> initializeFirebase() async {
  if (Firebase.apps.isNotEmpty) {
    return true;
  }

  // Android: utiliza a configuração nativa.
  if (!kIsWeb &&
      defaultTargetPlatform == TargetPlatform.android) {
    await Firebase.initializeApp();
    return true;
  }

  // Web: mantém a configuração do firebase.config.json.
  const apiKey =
      String.fromEnvironment('FIREBASE_API_KEY');
  const appId =
      String.fromEnvironment('FIREBASE_APP_ID');
  const sender =
      String.fromEnvironment('FIREBASE_MESSAGING_SENDER_ID');
  const project =
      String.fromEnvironment('FIREBASE_PROJECT_ID');

  if (apiKey.isEmpty && appId.isEmpty && project.isEmpty) {
    return false;
  }

  if ([apiKey, appId, sender, project]
      .any((value) => value.isEmpty)) {
    throw StateError(
      'Configuração Firebase incompleta. '
      'Confira firebase.config.json.',
    );
  }

  await Firebase.initializeApp(
    options: const FirebaseOptions(
      apiKey: apiKey,
      appId: appId,
      messagingSenderId: sender,
      projectId: project,
      authDomain:
          String.fromEnvironment('FIREBASE_AUTH_DOMAIN'),
      storageBucket:
          String.fromEnvironment('FIREBASE_STORAGE_BUCKET'),
    ),
  );

  return true;
}