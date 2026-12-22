import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'app.dart';
import 'services/api_client.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Membaca android/app/google-services.json.
  await Firebase.initializeApp();
  // Setiap request ke REST API membawa Firebase ID Token terbaru.
  ApiClient.tokenProvider =
      () async => FirebaseAuth.instance.currentUser?.getIdToken();
  runApp(RsAmanDamaiApp());
}