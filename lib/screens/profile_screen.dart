import 'package:material_ui/material_ui.dart';

import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../widgets/community_bottom_navigation.dart';
import 'community_home_screen.dart';
import 'community_map_screen.dart';
import 'about_yanapay_screen.dart';
import 'help_support_screen.dart';
import 'merchant_location_screen.dart';
import 'publication_menu_screen.dart';
import 'settings_screen.dart';
import 'splash_screen.dart';
import 'user_data_screen.dart';

/// Pantalla 06 · Mi perfil.
class ProfileScreen extends StatefulWidget {
  final UserModel user;

  const ProfileScreen({super.key, required this.user});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _isLoggingOut = false;

  bool get _canPublish => widget.user.isMerchant || widget.user.isDonor;

  Future<void> _confirmLogout() async {
    if (_isLoggingOut) return;
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.lightCream,
        title: const Text(
          'Cerrar sesión',
          style: TextStyle(
            fontFamily: AppTheme.titleFontFamily,
            fontWeight: FontWeight.w700,
            fontStyle: FontStyle.normal,
            color: AppColors.darkCoffee,
          ),
        ),
        content: const Text(
          '¿Quieres cerrar tu sesión de YANAPAY?',
          style: TextStyle(
            fontSize: 16,
            fontStyle: FontStyle.normal,
            color: AppColors.darkCoffee,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text(
              'Cancelar',
              style: TextStyle(
                color: AppColors.deepGreen,
                fontStyle: FontStyle.normal,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.deepGreen,
              foregroundColor: AppColors.lightCream,
              shape: const StadiumBorder(),
            ),
            child: const Text(
              'Cerrar sesión',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontStyle: FontStyle.normal,
              ),
            ),
          ),
        ],
      ),
    );

    if (shouldLogout != true || !mounted) return;
    setState(() => _isLoggingOut = true);
    try {
      await AuthService().logout();
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const SplashScreen()),
        (route) => false,
      );
    } catch (_) {
      if (mounted) {
        setState(() => _isLoggingOut = false);
        _showPending('No se pudo cerrar sesión. Inténtalo nuevamente.');
      }
    }
  }

  void _showPending(String feature) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('$feature estará disponible en una próxima pantalla.'),
          backgroundColor: AppColors.deepGreen,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  void _onNavigationSelected(int index) {
    if (index == 0) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => CommunityHomeScreen(user: widget.user),
        ),
      );
      return;
    }
    final profileIndex = _canPublish ? 3 : 2;
    if (index == profileIndex) return;
    if (index == 1 && _canPublish) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => PublicationMenuScreen(user: widget.user),
        ),
      );
      return;
    }
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => CommunityMapScreen(user: widget.user)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final displayName = widget.user.name.trim().isEmpty
        ? 'Usuario YANAPAY'
        : widget.user.name.trim();
    final initial = displayName.substring(0, 1).toUpperCase();
    final profileIndex = _canPublish ? 3 : 2;

    return Scaffold(
      backgroundColor: AppColors.cream,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 22),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: constraints.maxHeight - 30,
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.of(context).pushReplacement(
                          MaterialPageRoute(
                            builder: (_) =>
                                CommunityHomeScreen(user: widget.user),
                          ),
                        ),
                        icon: const Icon(Icons.arrow_back_rounded),
                        color: AppColors.darkCoffee,
                        iconSize: 29,
                      ),
                      const Expanded(
                        child: Text(
                          'Mi perfil',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: AppTheme.titleFontFamily,
                            fontSize: 25,
                            fontWeight: FontWeight.w700,
                            fontStyle: FontStyle.normal,
                            color: AppColors.darkCoffee,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => SettingsScreen()),
                        ),
                        icon: const Icon(Icons.settings_outlined),
                        color: AppColors.darkCoffee,
                        iconSize: 25,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  CircleAvatar(
                    radius: 57,
                    backgroundColor: AppColors.sand,
                    child: CircleAvatar(
                      radius: 52,
                      backgroundColor: AppColors.corn,
                      child: Text(
                        initial,
                        style: const TextStyle(
                          fontSize: 40,
                          fontWeight: FontWeight.w700,
                          color: AppColors.darkCoffee,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    displayName,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontFamily: AppTheme.titleFontFamily,
                      fontSize: 23,
                      fontWeight: FontWeight.w700,
                      fontStyle: FontStyle.normal,
                      color: AppColors.darkCoffee,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.deepGreen.withValues(alpha: .12),
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(
                        color: AppColors.deepGreen.withValues(alpha: .25),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(_roleIcon, color: AppColors.deepGreen, size: 19),
                        const SizedBox(width: 7),
                        Text(
                          widget.user.roleDisplayName,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            fontStyle: FontStyle.normal,
                            color: AppColors.deepGreen,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  _buildOption(
                    Icons.person_outline_rounded,
                    'Mis datos',
                    'Datos de tu cuenta',
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => UserDataScreen(user: widget.user),
                      ),
                    ),
                  ),
                  if (_canPublish)
                    _buildOption(
                      Icons.storefront_outlined,
                      'Mis publicaciones',
                      'Gestiona tus publicaciones',
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) =>
                              PublicationMenuScreen(user: widget.user),
                        ),
                      ),
                    )
                  else
                    _buildOption(
                      Icons.explore_outlined,
                      'Explorar publicaciones',
                      'Consulta alimentos disponibles',
                      onTap: () => Navigator.of(context).pushReplacement(
                        MaterialPageRoute(
                          builder: (_) =>
                              CommunityHomeScreen(user: widget.user),
                        ),
                      ),
                    ),
                  if (widget.user.isMerchant)
                    _buildOption(
                      Icons.storefront_outlined,
                      'Ubicación del establecimiento',
                      'Edita el punto visible para la comunidad',
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) =>
                              MerchantLocationScreen(merchant: widget.user),
                        ),
                      ),
                    ),
                  _buildOption(
                    Icons.help_outline_rounded,
                    'Ayuda y soporte',
                    'Resuelve tus dudas',
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const HelpSupportScreen(),
                      ),
                    ),
                  ),
                  _buildOption(
                    Icons.info_outline_rounded,
                    'Acerca de YANAPAY',
                    'Conoce nuestra comunidad',
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const AboutYanapayScreen(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: OutlinedButton.icon(
                      onPressed: _isLoggingOut ? null : _confirmLogout,
                      icon: _isLoggingOut
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.deepGreen,
                              ),
                            )
                          : const Icon(Icons.logout_rounded),
                      label: const Text(
                        'Cerrar sesión',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          fontStyle: FontStyle.normal,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.deepGreen,
                        side: const BorderSide(color: AppColors.deepGreen),
                        shape: const StadiumBorder(),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: CommunityBottomNavigation(
        user: widget.user,
        currentIndex: profileIndex,
        onSelected: _onNavigationSelected,
      ),
    );
  }

  IconData get _roleIcon {
    switch (widget.user.role) {
      case UserModel.roleMerchant:
        return Icons.storefront_rounded;
      case UserModel.roleDonor:
        return Icons.handshake_rounded;
      default:
        return Icons.groups_rounded;
    }
  }

  Widget _buildOption(
    IconData icon,
    String title,
    String subtitle, {
    VoidCallback? onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Material(
        color: AppColors.lightCream,
        borderRadius: BorderRadius.circular(17),
        child: InkWell(
          onTap: onTap ?? () => _showPending(title),
          borderRadius: BorderRadius.circular(17),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(17),
              border: Border.all(color: AppColors.sand.withValues(alpha: .65)),
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.deepGreen.withValues(alpha: .10),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, size: 22, color: AppColors.deepGreen),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          fontStyle: FontStyle.normal,
                          color: AppColors.darkCoffee,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          fontSize: 12,
                          fontStyle: FontStyle.normal,
                          color: AppColors.softCoffee,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  size: 25,
                  color: AppColors.darkCoffee,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
