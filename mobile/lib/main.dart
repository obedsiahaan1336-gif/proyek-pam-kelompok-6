
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'app.dart';
import 'services/api_client.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inisialisasi Firebase sesuai platform yang dijalankan.
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Mengambil Firebase ID Token terbaru untuk setiap request API.
  ApiClient.tokenProvider =
      () async => FirebaseAuth.instance.currentUser?.getIdToken();

  runApp(RsAmanDamaiApp());
}
