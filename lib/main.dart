import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

import 'debug/cloudinary_upload_diagnostic_screen.dart';
import 'firebase_options.dart';
import 'screens/splash_screen.dart';
import 'theme/app_theme.dart';

const bool _openCloudinaryDiagnostic = bool.fromEnvironment(
  'YANAPAY_OPEN_CLOUDINARY_DIAGNOSTIC',
  defaultValue: false,
);

const bool _useFirebaseEmulators = bool.fromEnvironment(
  'YANAPAY_USE_FIREBASE_EMULATORS',
  defaultValue: false,
);

const String _firebaseEmulatorHost = String.fromEnvironment(
  'YANAPAY_FIREBASE_EMULATOR_HOST',
  defaultValue: '127.0.0.1',
);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inicialización de Firebase con las credenciales del proyecto
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  if (kDebugMode && _useFirebaseEmulators) {
    FirebaseFirestore.instance.useFirestoreEmulator(
      _firebaseEmulatorHost,
      8080,
      automaticHostMapping: false,
    );
    await FirebaseAuth.instance.useAuthEmulator(
      _firebaseEmulatorHost,
      9099,
      automaticHostMapping: false,
    );
  }

  runApp(const YanapayApp());
}

/// Aplicación principal de YANAPAY.
/// Conecta el tema "Tierra y Maíz" y define SplashScreen como vista inicial.
class YanapayApp extends StatelessWidget {
  const YanapayApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'YANAPAY',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: kDebugMode && _openCloudinaryDiagnostic
          ? const CloudinaryUploadDiagnosticScreen()
          : const SplashScreen(),
    );
  }
}
