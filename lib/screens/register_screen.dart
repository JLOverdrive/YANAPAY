import 'package:material_ui/material_ui.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import 'provisional_home_screen.dart';

/// Pantalla de registro de YANAPAY (P02).
/// Registra nombre, correo, contraseña y tipo de perfil según RF_01.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _authService = AuthService();

  String _selectedRole = UserModel.roleBeneficiary;
  bool _isLoading = false;
  bool _obscurePassword = true;
  String? _errorMessage;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    setState(() => _errorMessage = null);

    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isLoading = true);

    try {
      final user = await _authService.register(
        name: _nameController.text,
        email: _emailController.text,
        password: _passwordController.text,
        role: _selectedRole,
      );

      if (mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(
            builder: (_) => ProvisionalHomeScreen(user: user),
          ),
          (route) => false,
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString();
        });
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Registro',
          style: TextStyle(
            fontFamily: AppTheme.titleFontFamily,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Título principal en Fraunces
                const Text(
                  'Crear cuenta',
                  style: TextStyle(
                    fontFamily: AppTheme.titleFontFamily,
                    fontSize: 26.0,
                    fontWeight: FontWeight.w700,
                    color: AppColors.deepGreen,
                  ),
                ),
                const SizedBox(height: 6.0),
                const Text(
                  'Encuentra y comparte alimentos en Sisid, sin desperdiciar',
                  style: TextStyle(
                    fontSize: 16.0,
                    color: AppColors.softCoffee,
                  ),
                ),
                const SizedBox(height: 20.0),

                // Mensaje de error general si ocurre
                if (_errorMessage != null)
                  Container(
                    margin: const EdgeInsets.only(bottom: 16.0),
                    padding: const EdgeInsets.all(14.0),
                    decoration: BoxDecoration(
                      color: AppColors.error.withValues(alpha: 0.12),
                      borderRadius: AppDimensions.borderRadiusSmall,
                      border: Border.all(
                        color: AppColors.error.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.error_outline_rounded,
                          color: AppColors.error,
                          size: 22,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            _errorMessage!,
                            style: const TextStyle(
                              fontSize: 16.0,
                              fontWeight: FontWeight.w600,
                              color: AppColors.error,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                // Campo: Nombre completo
                const Text(
                  'Nombre *',
                  style: TextStyle(
                    fontSize: 16.0,
                    fontWeight: FontWeight.w600,
                    color: AppColors.darkCoffee,
                  ),
                ),
                const SizedBox(height: 8.0),
                TextFormField(
                  controller: _nameController,
                  textInputAction: TextInputAction.next,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    hintText: 'Ej. Rosa María Chuqui',
                    helperText: 'Como te conocen las vecinas y comuneros',
                    helperStyle: TextStyle(
                      fontSize: 14.0,
                      color: AppColors.softCoffee,
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Por favor ingresa tu nombre completo';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 18.0),

                // Campo: Correo electrónico
                const Text(
                  'Correo electrónico *',
                  style: TextStyle(
                    fontSize: 16.0,
                    fontWeight: FontWeight.w600,
                    color: AppColors.darkCoffee,
                  ),
                ),
                const SizedBox(height: 8.0),
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    hintText: 'ejemplo@correo.com',
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Por favor ingresa un correo electrónico';
                    }
                    if (!value.contains('@') || !value.contains('.')) {
                      return 'Ingresa un correo válido (ej. nombre@correo.com)';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 18.0),

                // Campo: Contraseña
                const Text(
                  'Contraseña *',
                  style: TextStyle(
                    fontSize: 16.0,
                    fontWeight: FontWeight.w600,
                    color: AppColors.darkCoffee,
                  ),
                ),
                const SizedBox(height: 8.0),
                TextFormField(
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  textInputAction: TextInputAction.done,
                  decoration: InputDecoration(
                    hintText: 'Crea una clave segura (mínimo 6 caracteres)',
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        color: AppColors.softCoffee,
                      ),
                      onPressed: () {
                        setState(() {
                          _obscurePassword = !_obscurePassword;
                        });
                      },
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Por favor ingresa una contraseña';
                    }
                    if (value.length < 6) {
                      return 'La contraseña debe tener al menos 6 caracteres';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 24.0),

                // Selector de Tipo de Perfil
                const Text(
                  'Tipo de perfil *',
                  style: TextStyle(
                    fontSize: 16.0,
                    fontWeight: FontWeight.w700,
                    color: AppColors.darkCoffee,
                  ),
                ),
                const SizedBox(height: 4.0),
                const Text(
                  'Selecciona cómo deseas participar en la comunidad:',
                  style: TextStyle(
                    fontSize: 16.0,
                    color: AppColors.softCoffee,
                  ),
                ),
                const SizedBox(height: 12.0),

                // Opción 1: Comerciante
                _buildRoleCard(
                  roleKey: UserModel.roleMerchant,
                  title: 'Comerciante',
                  description:
                      'Publica tus promociones y registra los víveres prepagados de tu local',
                  icon: Icons.store_mall_directory_outlined,
                ),
                const SizedBox(height: 10.0),

                // Opción 2: Ciudadano solidario
                _buildRoleCard(
                  roleKey: UserModel.roleDonor,
                  title: 'Ciudadano solidario',
                  description:
                      'Anuncia los alimentos que quieres donar o un día de entrega',
                  icon: Icons.volunteer_activism_outlined,
                ),
                const SizedBox(height: 10.0),

                // Opción 3: Persona interesada
                _buildRoleCard(
                  roleKey: UserModel.roleBeneficiary,
                  title: 'Persona interesada',
                  description:
                      'Encuentra promociones, donaciones y víveres prepagados cerca de ti',
                  icon: Icons.search_rounded,
                ),
                const SizedBox(height: 28.0),

                // Botón Crear cuenta
                ElevatedButton(
                  onPressed: _isLoading ? null : _handleRegister,
                  child: _isLoading
                      ? const SizedBox(
                          height: 24.0,
                          width: 24.0,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: AppColors.lightCream,
                          ),
                        )
                      : const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Crear cuenta',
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
                const SizedBox(height: 20.0),

                // Enlace a Inicio de Sesión
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      '¿Ya tienes cuenta? ',
                      style: TextStyle(
                        fontSize: 16.0,
                        color: AppColors.softCoffee,
                      ),
                    ),
                    GestureDetector(
                      onTap: () => Navigator.of(context).pop(),
                      child: const Text(
                        'Iniciar sesión',
                        style: TextStyle(
                          fontSize: 16.0,
                          fontWeight: FontWeight.w700,
                          color: AppColors.deepGreen,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16.0),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Construye una tarjeta seleccionable para cada perfil de usuario.
  Widget _buildRoleCard({
    required String roleKey,
    required String title,
    required String description,
    required IconData icon,
  }) {
    final bool isSelected = _selectedRole == roleKey;

    return InkWell(
      onTap: () {
        setState(() {
          _selectedRole = roleKey;
        });
      },
      borderRadius: AppDimensions.borderRadiusMedium,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(16.0),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.deepGreen.withValues(alpha: 0.08)
              : AppColors.lightCream,
          borderRadius: AppDimensions.borderRadiusMedium,
          border: Border.all(
            color: isSelected ? AppColors.deepGreen : AppColors.sand,
            width: isSelected ? 2.0 : 1.0,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10.0),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.deepGreen : AppColors.sand.withValues(alpha: 0.3),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 22.0,
                color: isSelected ? AppColors.lightCream : AppColors.darkCoffee,
              ),
            ),
            const SizedBox(width: 14.0),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontFamily: AppTheme.titleFontFamily,
                      fontSize: 18.0,
                      fontWeight: FontWeight.w700,
                      color: isSelected
                          ? AppColors.deepGreen
                          : AppColors.darkCoffee,
                    ),
                  ),
                  const SizedBox(height: 4.0),
                  Text(
                    description,
                    style: const TextStyle(
                      fontSize: 16.0,
                      color: AppColors.softCoffee,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8.0),
            Icon(
              isSelected
                  ? Icons.check_circle_rounded
                  : Icons.radio_button_unchecked,
              color: isSelected ? AppColors.deepGreen : AppColors.sand,
              size: 24.0,
            ),
          ],
        ),
      ),
    );
  }
}
