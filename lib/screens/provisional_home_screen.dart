import 'package:material_ui/material_ui.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import 'login_screen.dart';

/// Pantalla provisional que recibe al usuario tras registrarse o iniciar sesión.
/// Muestra el título correspondiente a su perfil y un botón para cerrar sesión.
class ProvisionalHomeScreen extends StatelessWidget {
  final UserModel user;

  const ProvisionalHomeScreen({
    super.key,
    required this.user,
  });

  /// Título de bienvenida según el perfil oficial.
  String get _screenTitle {
    switch (user.role) {
      case UserModel.roleMerchant:
        return 'Panel de Comerciante';
      case UserModel.roleDonor:
        return 'Panel de Ciudadano Solidario';
      case UserModel.roleBeneficiary:
        return 'Inicio - Persona Interesada';
      default:
        return 'Inicio';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _screenTitle,
          style: const TextStyle(
            fontFamily: AppTheme.titleFontFamily,
            fontWeight: FontWeight.w700,
          ),
        ),
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Tarjeta informativa con los datos del usuario conectado
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.account_circle_outlined,
                        size: 64,
                        color: AppColors.deepGreen,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        user.name,
                        style: const TextStyle(
                          fontFamily: AppTheme.titleFontFamily,
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: AppColors.darkCoffee,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        user.email,
                        style: const TextStyle(
                          fontSize: 16,
                          color: AppColors.softCoffee,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.sand.withValues(alpha: 0.4),
                          borderRadius: AppDimensions.borderRadiusSmall,
                        ),
                        child: Text(
                          user.roleDisplayName,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: AppColors.darkCoffee,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Sesión iniciada con éxito.\nLas funciones completas de este perfil se programarán en los siguientes módulos.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  color: AppColors.softCoffee,
                ),
              ),
              const Spacer(),
              // Botón para cerrar sesión
              ElevatedButton.icon(
                onPressed: () async {
                  await AuthService().logout();
                  if (context.mounted) {
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(
                        builder: (_) => const LoginScreen(),
                      ),
                      (route) => false,
                    );
                  }
                },
                icon: const Icon(Icons.logout, size: 20),
                label: const Text('Cerrar sesión'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
