import 'package:firebase_auth/firebase_auth.dart';
import 'package:geolocator/geolocator.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../services/auth_service.dart';
import '../theme/app_theme.dart';

class SettingsScreen extends StatefulWidget {
  final AuthService authService;

  SettingsScreen({super.key, AuthService? authService})
    : authService = authService ?? AuthService();

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String _version = 'Consultando versión…';
  bool _sendingReset = false;

  User? get _firebaseUser => widget.authService.currentUser;

  bool get _usesPassword =>
      _firebaseUser?.providerData.any(
        (item) => item.providerId == 'password',
      ) ??
      false;

  @override
  void initState() {
    super.initState();
    _loadVersion();
  }

  Future<void> _loadVersion() async {
    final info = await PackageInfo.fromPlatform();
    if (mounted) {
      setState(() => _version = '${info.version} (${info.buildNumber})');
    }
  }

  Future<void> _sendPasswordReset() async {
    final email = _firebaseUser?.email;
    if (_sendingReset || email == null || email.isEmpty) return;
    setState(() => _sendingReset = true);
    try {
      await widget.authService.sendPasswordResetEmail(email);
      if (mounted) {
        _showMessage(
          'Enlace de restablecimiento enviado al correo de la cuenta.',
        );
      }
    } catch (error) {
      if (mounted) {
        _showMessage(error.toString());
      }
    } finally {
      if (mounted) setState(() => _sendingReset = false);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(title: const Text('Configuración')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _section('Ubicación', [
            ListTile(
              leading: const Icon(
                Icons.location_on_outlined,
                color: AppColors.deepGreen,
              ),
              title: const Text('Permisos de ubicación'),
              subtitle: const Text(
                'Administra el permiso desde los ajustes de Android.',
              ),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => Geolocator.openLocationSettings(),
            ),
          ]),
          _section('Seguridad', [
            ListTile(
              leading: const Icon(
                Icons.lock_outline_rounded,
                color: AppColors.deepGreen,
              ),
              title: const Text('Restablecer contraseña'),
              subtitle: Text(
                _usesPassword
                    ? 'Recibirás un enlace en el correo de tu cuenta.'
                    : 'Esta cuenta no utiliza autenticación por contraseña.',
              ),
              trailing: _usesPassword
                  ? IconButton(
                      onPressed: _sendingReset ? null : _sendPasswordReset,
                      icon: _sendingReset
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.send_outlined),
                    )
                  : null,
            ),
          ]),
          _section('Información', [
            ListTile(
              leading: const Icon(
                Icons.info_outline_rounded,
                color: AppColors.deepGreen,
              ),
              title: const Text('Versión de la aplicación'),
              subtitle: Text(_version),
            ),
          ]),
        ],
      ),
    );
  }

  Widget _section(String title, List<Widget> children) {
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
            child: Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: AppColors.deepGreen,
              ),
            ),
          ),
          ...children,
        ],
      ),
    );
  }
}
