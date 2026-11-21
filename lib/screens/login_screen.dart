import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import 'provisional_home_screen.dart';
import 'register_screen.dart';
import 'role_selection_screen.dart';

const _loginText = Color(0xFF10251F);

/// Pantalla 02 · Iniciar sesión.
///
/// El acceso con correo y contraseña usa el AuthService existente. Google y
/// la recuperación de contraseña se muestran como funciones pendientes hasta
/// que se autorice su implementación en Firebase.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _authService = AuthService();

  bool _isLoading = false;
  bool _isGoogleLoading = false;
  bool _obscurePassword = true;
  String? _errorMessage;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _errorMessage = null);

    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isLoading = true);

    try {
      final user = await _authService.login(
        email: _emailController.text,
        password: _passwordController.text,
      );

      if (mounted && user.hasRole) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(
            builder: (_) => ProvisionalHomeScreen(user: user),
          ),
          (route) => false,
        );
      } else if (mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => RoleSelectionScreen(user: user)),
          (route) => false,
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _errorMessage = e.toString());
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _handleGoogleSignIn() async {
    if (_isLoading || _isGoogleLoading) {
      return;
    }

    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _errorMessage = null;
      _isGoogleLoading = true;
    });

    try {
      final result = await _authService.signInWithGoogle();

      if (!mounted || result.cancelled) {
        return;
      }

      if (result.profile != null && result.profile!.hasRole) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(
            builder: (_) => ProvisionalHomeScreen(user: result.profile!),
          ),
          (route) => false,
        );
      } else if (result.requiresRoleSelection && result.profile != null) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(
            builder: (_) => RoleSelectionScreen(user: result.profile!),
          ),
          (route) => false,
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _errorMessage = e.toString());
      }
    } finally {
      if (mounted) {
        setState(() => _isGoogleLoading = false);
      }
    }
  }

  void _showPendingFeature(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: AppColors.deepGreen,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      body: Stack(
        children: [
          const _LoginCornerDecorations(),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight - 32,
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Align(
                            alignment: Alignment.centerLeft,
                            child: IconButton(
                              onPressed: () => Navigator.of(context).maybePop(),
                              icon: const Icon(Icons.arrow_back_rounded),
                              color: _loginText,
                              tooltip: 'Volver',
                            ),
                          ),
                          const SizedBox(height: 2),
                          Center(
                            child: Image.asset(
                              'assets/images/yanapay_logo_claro.png',
                              width: 86,
                              height: 104,
                              fit: BoxFit.contain,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'YANAPAY',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: AppColors.deepGreen,
                              fontFamily: AppTheme.bodyFontFamily,
                              fontSize: 30,
                              fontWeight: FontWeight.w800,
                              fontStyle: FontStyle.normal,
                              letterSpacing: 1.2,
                            ),
                          ),
                          const SizedBox(height: 26),
                          const Text(
                            'Bienvenido de nuevo',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: _loginText,
                              fontFamily: AppTheme.bodyFontFamily,
                              fontSize: 28,
                              fontWeight: FontWeight.w800,
                              fontStyle: FontStyle.normal,
                              height: 1.1,
                            ),
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'Ingresa a tu cuenta y sigue\ncompartiendo con tu comunidad.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: AppColors.softCoffee,
                              fontFamily: AppTheme.bodyFontFamily,
                              fontSize: 17,
                              fontStyle: FontStyle.normal,
                              height: 1.25,
                            ),
                          ),
                          const SizedBox(height: 28),
                          TextFormField(
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            autofillHints: const [AutofillHints.email],
                            decoration: _fieldDecoration(
                              hintText: 'tu@correo.com',
                              icon: Icons.mail_outline_rounded,
                            ),
                            validator: (value) {
                              final email = value?.trim() ?? '';
                              if (email.isEmpty) {
                                return 'Ingresa tu correo electrónico';
                              }
                              if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                                  .hasMatch(email)) {
                                return 'Ingresa un correo válido';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: _passwordController,
                            obscureText: _obscurePassword,
                            textInputAction: TextInputAction.done,
                            autofillHints: const [AutofillHints.password],
                            onFieldSubmitted: (_) => _handleLogin(),
                            decoration: _fieldDecoration(
                              hintText: '••••••••',
                              icon: Icons.lock_outline_rounded,
                              suffixIcon: IconButton(
                                onPressed: () => setState(
                                  () => _obscurePassword = !_obscurePassword,
                                ),
                                icon: Icon(
                                  _obscurePassword
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                ),
                                color: AppColors.softCoffee,
                                tooltip: _obscurePassword
                                    ? 'Mostrar contraseña'
                                    : 'Ocultar contraseña',
                              ),
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Ingresa tu contraseña';
                              }
                              return null;
                            },
                          ),
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton(
                              onPressed: () => _showPendingFeature(
                                'La recuperación de contraseña aún no está implementada.',
                              ),
                              style: TextButton.styleFrom(
                                foregroundColor: AppColors.deepGreen,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                ),
                                textStyle: const TextStyle(
                                  fontFamily: AppTheme.bodyFontFamily,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  fontStyle: FontStyle.normal,
                                ),
                              ),
                              child: const Text('¿Olvidaste tu contraseña?'),
                            ),
                          ),
                          if (_errorMessage != null) ...[
                            _ErrorMessage(message: _errorMessage!),
                            const SizedBox(height: 14),
                          ],
                          const SizedBox(height: 4),
                          SizedBox(
                            height: 56,
                            child: ElevatedButton(
                              onPressed: _isLoading ? null : _handleLogin,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.deepGreen,
                                foregroundColor: AppColors.lightCream,
                                disabledBackgroundColor:
                                    AppColors.deepGreen.withValues(alpha: 0.55),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(30),
                                ),
                                textStyle: const TextStyle(
                                  fontFamily: AppTheme.bodyFontFamily,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  fontStyle: FontStyle.normal,
                                ),
                              ),
                              child: _isLoading
                                  ? const SizedBox(
                                      width: 24,
                                      height: 24,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.5,
                                        color: _loginText,
                                      ),
                                    )
                                  : const Text('Iniciar sesión'),
                            ),
                          ),
                          const SizedBox(height: 22),
                          const _ContinueDivider(),
                          const SizedBox(height: 14),
                          SizedBox(
                            height: 54,
                            child: OutlinedButton.icon(
                              onPressed: _isLoading || _isGoogleLoading
                                  ? null
                                  : _handleGoogleSignIn,
                              icon: _isGoogleLoading
                                  ? const SizedBox(
                                      width: 22,
                                      height: 22,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.2,
                                        color: _loginText,
                                      ),
                                    )
                                  : SvgPicture.asset(
                                      'assets/images/google_g.svg',
                                      width: 22,
                                      height: 22,
                                    ),
                              label: Text(
                                _isGoogleLoading
                                    ? 'Conectando con Google...'
                                    : 'Continuar con Google',
                              ),
                              style: OutlinedButton.styleFrom(
                                backgroundColor: AppColors.lightCream,
                                foregroundColor: _loginText,
                                side: BorderSide(
                                  color: AppColors.sand.withValues(alpha: 0.8),
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(28),
                                ),
                                textStyle: const TextStyle(
                                  fontFamily: AppTheme.bodyFontFamily,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  fontStyle: FontStyle.normal,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 26),
                          Wrap(
                            alignment: WrapAlignment.center,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              const Text(
                                '¿No tienes cuenta? ',
                                style: TextStyle(
                                  color: AppColors.softCoffee,
                                  fontSize: 16,
                                  fontStyle: FontStyle.normal,
                                ),
                              ),
                              TextButton(
                                onPressed: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => const RegisterScreen(),
                                    ),
                                  );
                                },
                                style: TextButton.styleFrom(
                                  foregroundColor: AppColors.deepGreen,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 2,
                                  ),
                                  textStyle: const TextStyle(
                                    fontFamily: AppTheme.bodyFontFamily,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                    fontStyle: FontStyle.normal,
                                  ),
                                ),
                                child: const Text('Regístrate'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  InputDecoration _fieldDecoration({
    required String hintText,
    required IconData icon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hintText,
      prefixIcon: Icon(icon, color: _loginText, size: 24),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: AppColors.lightCream,
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(30),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(30),
        borderSide: BorderSide(color: AppColors.sand.withValues(alpha: 0.5)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(30),
        borderSide: const BorderSide(color: AppColors.deepGreen, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(30),
        borderSide: const BorderSide(color: AppColors.error),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(30),
        borderSide: const BorderSide(color: AppColors.error, width: 2),
      ),
      hintStyle: const TextStyle(
        color: AppColors.softCoffee,
        fontFamily: AppTheme.bodyFontFamily,
        fontSize: 16,
        fontStyle: FontStyle.normal,
      ),
    );
  }
}

class _ErrorMessage extends StatelessWidget {
  final String message;

  const _ErrorMessage({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.error.withValues(alpha: 0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.error_outline_rounded, color: AppColors.error),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color: AppColors.error,
                fontSize: 16,
                fontWeight: FontWeight.w700,
                fontStyle: FontStyle.normal,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ContinueDivider extends StatelessWidget {
  const _ContinueDivider();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(child: Divider(color: AppColors.sand)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Text(
            'O continúa con',
            style: TextStyle(
              color: AppColors.softCoffee,
              fontFamily: AppTheme.bodyFontFamily,
              fontSize: 15,
              fontStyle: FontStyle.normal,
            ),
          ),
        ),
        const Expanded(child: Divider(color: AppColors.sand)),
      ],
    );
  }
}

class _LoginCornerDecorations extends StatelessWidget {
  const _LoginCornerDecorations();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Stack(
        children: [
          Positioned(
            top: -52,
            right: -42,
            child: _cornerLeaf(
              const Color(0xFFB9F34A).withValues(alpha: 0.40),
              const BorderRadius.only(bottomLeft: Radius.circular(130)),
            ),
          ),
          Positioned(
            top: -24,
            right: -58,
            child: _cornerLeaf(
              const Color(0xFF83C91D).withValues(alpha: 0.25),
              const BorderRadius.only(bottomLeft: Radius.circular(120)),
            ),
          ),
          Positioned(
            bottom: -56,
            left: -42,
            child: _cornerLeaf(
              const Color(0xFFB9F34A).withValues(alpha: 0.40),
              const BorderRadius.only(topRight: Radius.circular(130)),
            ),
          ),
          Positioned(
            bottom: -26,
            left: -58,
            child: _cornerLeaf(
              const Color(0xFF83C91D).withValues(alpha: 0.25),
              const BorderRadius.only(topRight: Radius.circular(120)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _cornerLeaf(Color color, BorderRadius borderRadius) {
    return Container(
      width: 150,
      height: 132,
      decoration: BoxDecoration(color: color, borderRadius: borderRadius),
    );
  }
}
