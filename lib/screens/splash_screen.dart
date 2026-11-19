import 'package:material_ui/material_ui.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import 'login_screen.dart';
import 'provisional_home_screen.dart';
import 'register_screen.dart';

/// Pantalla de bienvenida / presentación de YANAPAY (P01).
/// Muestra la identidad visual comunitaria y verifica si existe sesión activa.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final _authService = AuthService();
  bool _isCheckingSession = true;

  @override
  void initState() {
    super.initState();
    _checkExistingSession();
  }

  /// Verifica si el usuario ya inició sesión previamente en este dispositivo.
  Future<void> _checkExistingSession() async {
    final currentFirebaseUser = _authService.currentUser;
    if (currentFirebaseUser != null) {
      try {
        final profile = await _authService.getUserProfile(currentFirebaseUser.uid);
        if (profile != null && mounted) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (_) => ProvisionalHomeScreen(user: profile),
            ),
          );
          return;
        }
      } catch (_) {
        // Si no hay conexión o falla la lectura, se queda en la pantalla de bienvenida
      }
    }

    if (mounted) {
      setState(() {
        _isCheckingSession = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isCheckingSession) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(
            color: AppColors.deepGreen,
          ),
        ),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 12.0),

              // Motivo andino decorativo superior
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildDiamond(AppColors.deepGreen),
                  const SizedBox(width: 6),
                  _buildDiamond(AppColors.terracotta),
                  const SizedBox(width: 6),
                  _buildDiamond(AppColors.corn),
                  const SizedBox(width: 6),
                  _buildDiamond(AppColors.terracotta),
                  const SizedBox(width: 6),
                  _buildDiamond(AppColors.deepGreen),
                ],
              ),
              const SizedBox(height: 16.0),

              // Logotipo oficial
              Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(44.0),
                  child: Image.asset(
                    'assets/images/logo.png',
                    width: 88.0,
                    height: 88.0,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
              const SizedBox(height: 14.0),

              // Título de la app en Fraunces
              const Center(
                child: Text(
                  'YANAPAY',
                  style: TextStyle(
                    fontFamily: AppTheme.titleFontFamily,
                    fontSize: 32.0,
                    fontWeight: FontWeight.w700,
                    color: AppColors.deepGreen,
                    letterSpacing: 2.0,
                  ),
                ),
              ),
              const SizedBox(height: 4.0),

              // Localidad oficial
              const Center(
                child: Text(
                  'COMUNIDAD DE SISID • CANTÓN EL TAMBO, CAÑAR',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14.0,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.0,
                    color: AppColors.deepGreen,
                  ),
                ),
              ),
              const SizedBox(height: 12.0),

              // Lema comunitario
              const Center(
                child: Text(
                  '“Promociones y apoyo solidario\npara nuestra comunidad”',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: AppTheme.titleFontFamily,
                    fontSize: 20.0,
                    fontStyle: FontStyle.italic,
                    fontWeight: FontWeight.w700,
                    color: AppColors.darkCoffee,
                  ),
                ),
              ),
              const SizedBox(height: 24.0),

              // Tarjetas informativas de los 3 tipos de apoyo (P01)
              _buildSupportTypeCard(
                tag: 'Promociones',
                tagColor: AppColors.promotion,
                title: 'Comercios de alimentos',
                description:
                    'Comerciantes ofrecen promociones con descuento para toda la comunidad.',
              ),
              const SizedBox(height: 12.0),

              _buildSupportTypeCard(
                tag: 'Donaciones',
                tagColor: AppColors.donation,
                title: 'Apoyo directo',
                description:
                    'Alimentos entregados por ciudadanos solidarios en días y puntos fijados.',
              ),
              const SizedBox(height: 12.0),

              _buildSupportTypeCard(
                tag: 'Víveres prepagados',
                tagColor: AppColors.prepaidSupplies,
                tagTextColor: AppColors.prepaidSuppliesOnColor,
                title: 'En tiendas locales',
                description:
                    'Alimentos abonados por personas solidarias para retiro en tiendas.',
              ),
              const SizedBox(height: 32.0),

              // Botones de acción principales
              ElevatedButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const RegisterScreen(),
                    ),
                  );
                },
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Registrarme',
                      style: TextStyle(
                        fontSize: 16.0,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(width: 8),
                    Icon(Icons.arrow_forward, size: 20),
                  ],
                ),
              ),
              const SizedBox(height: 12.0),

              OutlinedButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const LoginScreen(),
                    ),
                  );
                },
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Iniciar sesión',
                      style: TextStyle(
                        fontSize: 16.0,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(width: 8),
                    Icon(Icons.arrow_forward, size: 20),
                  ],
                ),
              ),
              const SizedBox(height: 24.0),

              // Pie de pantalla
              const Center(
                child: Text(
                  'Yanapay • Sisid, cantón El Tambo, Cañar, Ecuador',
                  style: TextStyle(
                    fontSize: 14.0,
                    color: AppColors.softCoffee,
                  ),
                ),
              ),
              const SizedBox(height: 8.0),
            ],
          ),
        ),
      ),
    );
  }

  /// Construye un rombo andino decorativo.
  Widget _buildDiamond(Color color) {
    return Transform.rotate(
      angle: 0.785398, // 45 grados en radianes
      child: Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(1.5),
        ),
      ),
    );
  }

  /// Tarjeta explicativa de cada tipo de apoyo con su color distintivo.
  Widget _buildSupportTypeCard({
    required String tag,
    required Color tagColor,
    Color tagTextColor = AppColors.lightCream,
    required String title,
    required String description,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10.0,
                    vertical: 4.0,
                  ),
                  decoration: BoxDecoration(
                    color: tagColor,
                    borderRadius: AppDimensions.borderRadiusSmall,
                  ),
                  child: Text(
                    tag,
                    style: TextStyle(
                      fontSize: 14.0,
                      fontWeight: FontWeight.w700,
                      color: tagTextColor,
                    ),
                  ),
                ),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14.0,
                    color: AppColors.softCoffee,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8.0),
            Text(
              description,
              style: const TextStyle(
                fontSize: 16.0,
                color: AppColors.darkCoffee,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
