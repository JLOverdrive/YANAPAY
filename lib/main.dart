import 'package:material_ui/material_ui.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'screens/splash_screen.dart';
import 'theme/app_theme.dart';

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
      home: const SplashScreen(),
    );
  }
}
