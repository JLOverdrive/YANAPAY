import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import 'login_screen.dart';
import 'provisional_home_screen.dart';
import 'role_selection_screen.dart';

/// Pantalla de bienvenida de YANAPAY.
///
/// Mantiene la comprobación de sesión activa y presenta el acceso al login
/// sobre la composición visual de la pantalla 01.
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

  /// Conserva la redirección existente para una sesión válida.
  Future<void> _checkExistingSession() async {
    final currentFirebaseUser = _authService.currentUser;
    if (currentFirebaseUser != null) {
      try {
        final profile = await _authService.getUserProfile(
          currentFirebaseUser.uid,
        );
        if (profile != null && mounted) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (_) => profile.hasRole
                  ? ProvisionalHomeScreen(user: profile)
                  : RoleSelectionScreen(user: profile),
            ),
          );
          return;
        }
      } catch (_) {
        // Si no se puede consultar el perfil, se muestra la bienvenida.
      }
    }

    if (mounted) {
      setState(() => _isCheckingSession = false);
    }
  }

  void _openLogin() {
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const LoginScreen()));
  }

  @override
  Widget build(BuildContext context) {
    if (_isCheckingSession) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: AppColors.deepGreen),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.cream,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final screenHeight = constraints.maxHeight;
            final headerMinimum = math.min(220.0, screenHeight * 0.45);
            final headerMaximum = math.max(headerMinimum, screenHeight * 0.55);
            final headerHeight = (screenHeight * 0.30)
                .clamp(headerMinimum, headerMaximum)
                .toDouble();
            final imageTop = headerHeight - 24.0;
            final panelMaximum = math.max(0.0, screenHeight - 140.0);
            final panelMinimum = math.min(imageTop + 220.0, panelMaximum);
            final creamTop = (screenHeight * 0.79)
                .clamp(panelMinimum, panelMaximum)
                .toDouble();
            final imageHeight = math.max(0.0, creamTop - imageTop + 92.0);
            final buttonTop = math.min(
              creamTop + 54.0,
              math.max(0.0, screenHeight - 58.0),
            );

            return Stack(
              fit: StackFit.expand,
              children: [
                // La fotografía queda visible y sin una capa verde global.
                Positioned(
                  top: imageTop,
                  left: 0,
                  right: 0,
                  height: imageHeight,
                  child: Image.asset(
                    'assets/images/vegetables_basket.png',
                    fit: BoxFit.cover,
                    alignment: Alignment.bottomCenter,
                  ),
                ),

                // Encabezado sólido que se superpone a la parte superior de la foto.
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: headerHeight,
                  child: ClipPath(
                    clipper: _GreenHeaderClipper(),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            AppColors.deepGreen,
                            AppColors.deepGreen.withValues(alpha: 0.94),
                            AppColors.deepGreen.withValues(alpha: 0.56),
                          ],
                          stops: const [0.0, 0.62, 1.0],
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Column(
                          children: [
                            const SizedBox(height: 10),
                            Image.asset(
                              'assets/images/yanapay_logo_transparente.png',
                              width: 82,
                              height: 102,
                              fit: BoxFit.contain,
                            ),
                            const SizedBox(height: 2),
                            const Text(
                              'YANAPAY',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: AppColors.lightCream,
                                fontFamily: AppTheme.bodyFontFamily,
                                fontSize: 35,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.8,
                                height: 1.0,
                              ),
                            ),
                            const SizedBox(height: 9),
                            const Text(
                              'Alimentos que\nnos unen',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: AppColors.lightCream,
                                fontFamily: AppTheme.bodyFontFamily,
                                fontSize: 21,
                                fontStyle: FontStyle.italic,
                                fontWeight: FontWeight.w700,
                                height: 1.12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                // Panel crema con borde superior curvo y sin espacio sobrante excesivo.
                Positioned(
                  top: creamTop,
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: ClipPath(
                    clipper: _CreamPanelClipper(),
                    child: const ColoredBox(color: AppColors.cream),
                  ),
                ),

                Positioned(
                  top: creamTop + 18,
                  left: 0,
                  right: 0,
                  child: const _PageIndicator(),
                ),

                Positioned(
                  top: buttonTop,
                  left: 32,
                  right: 32,
                  child: SizedBox(
                    height: 58,
                    child: ElevatedButton(
                      onPressed: _openLogin,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.deepGreen,
                        foregroundColor: AppColors.lightCream,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(32),
                        ),
                        textStyle: const TextStyle(
                          fontFamily: AppTheme.bodyFontFamily,
                          fontSize: 19,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('Comenzar'),
                          SizedBox(width: 14),
                          Icon(Icons.arrow_forward_rounded, size: 27),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _PageIndicator extends StatelessWidget {
  const _PageIndicator();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _dot(AppColors.deepGreen),
        const SizedBox(width: 11),
        _dot(AppColors.cream),
        const SizedBox(width: 11),
        _dot(AppColors.cream),
      ],
    );
  }

  Widget _dot(Color color) {
    return Container(
      width: 12,
      height: 12,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

class _GreenHeaderClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path()..lineTo(0, size.height - 34);
    path.quadraticBezierTo(
      size.width * 0.50,
      size.height + 34,
      size.width,
      size.height - 34,
    );
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

class _CreamPanelClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path()..moveTo(0, 38);
    path.quadraticBezierTo(size.width * 0.50, -24, size.width, 38);
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
