import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:firebase_core/firebase_core.dart';
import 'debug/cloudinary_upload_diagnostic_screen.dart';
import 'firebase_options.dart';
import 'screens/splash_screen.dart';
import 'theme/app_theme.dart';

const bool _openCloudinaryDiagnostic = bool.fromEnvironment(
  'YANAPAY_OPEN_CLOUDINARY_DIAGNOSTIC',
  defaultValue: false,
);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inicialización de Firebase con las credenciales del proyecto
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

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
