import 'package:material_ui/material_ui.dart';

import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import 'merchant_location_screen.dart';
import 'provisional_home_screen.dart';

/// Pantalla 04 · Seleccionar perfil.
class RoleSelectionScreen extends StatefulWidget {
  final UserModel user;

  const RoleSelectionScreen({super.key, required this.user});

  @override
  State<RoleSelectionScreen> createState() => _RoleSelectionScreenState();
}

class _RoleSelectionScreenState extends State<RoleSelectionScreen> {
  final _authService = AuthService();
  final _establishmentController = TextEditingController();
  final _communityController = TextEditingController(text: 'Sisid');
  String? _selectedRole;
  bool _isSaving = false;
  String? _errorMessage;

  @override
  void dispose() {
    _establishmentController.dispose();
    _communityController.dispose();
    super.dispose();
  }

  Future<void> _saveRole() async {
    final role = _selectedRole;
    if (role == null || _isSaving) return;

    if (role == UserModel.roleMerchant &&
        (_establishmentController.text.trim().isEmpty ||
            _communityController.text.trim().isEmpty)) {
      setState(
        () => _errorMessage =
            'Completa el nombre y la comunidad de tu establecimiento.',
      );
      return;
    }

    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    try {
      final user = await _authService.assignRole(
        role,
        establishmentName: role == UserModel.roleMerchant
            ? _establishmentController.text
            : null,
        community: role == UserModel.roleMerchant
            ? _communityController.text
            : null,
      );
      if (!mounted) return;
      if (role == UserModel.roleMerchant) {
        await Navigator.of(context).push<bool>(
          MaterialPageRoute(
            builder: (_) => MerchantLocationScreen(merchant: user),
          ),
        );
        if (!mounted) return;
      }
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => ProvisionalHomeScreen(user: user)),
        (route) => false,
      );
    } catch (e) {
      if (mounted) setState(() => _errorMessage = e.toString());
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      body: Stack(
        children: [
          const _RoleCornerDecorations(),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(22, 8, 22, 24),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: Column(
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: IconButton(
                          onPressed: _isSaving
                              ? null
                              : () => Navigator.of(context).pop(),
                          icon: const Icon(Icons.arrow_back_rounded),
                          iconSize: 30,
                          color: AppColors.darkCoffee,
                        ),
                      ),
                      Image.asset(
                        'assets/images/yanapay_logo_claro.png',
                        width: 68,
                        height: 68,
                        fit: BoxFit.contain,
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'YANAPAY',
                        style: TextStyle(
                          fontFamily: AppTheme.titleFontFamily,
                          fontSize: 25,
                          fontWeight: FontWeight.w700,
                          fontStyle: FontStyle.normal,
                          color: AppColors.deepGreen,
                        ),
                      ),
                      const SizedBox(height: 18),
                      const Text(
                        'Elige tu perfil',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: AppTheme.titleFontFamily,
                          fontSize: 27,
                          fontWeight: FontWeight.w700,
                          fontStyle: FontStyle.normal,
                          color: AppColors.darkCoffee,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Selecciona el tipo de usuario con el que\nparticiparás en YANAPAY.\nEsta elección es única y permanente.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14,
                          height: 1.3,
                          fontStyle: FontStyle.normal,
                          color: AppColors.darkCoffee,
                        ),
                      ),
                      const SizedBox(height: 18),
                      _buildRoleCard(
                        role: UserModel.roleMerchant,
                        title: 'Comerciante',
                        description:
                            'Publica y administra\nproductos con descuentos.',
                        icon: Icons.storefront_rounded,
                        iconColor: const Color(0xFFEAF6B9),
                        iconForeground: AppColors.deepGreen,
                      ),
                      const SizedBox(height: 10),
                      if (_selectedRole == UserModel.roleMerchant) ...[
                        _buildMerchantFields(),
                        const SizedBox(height: 10),
                      ],
                      _buildRoleCard(
                        role: UserModel.roleDonor,
                        title: 'Donante',
                        description:
                            'Publica y administra\ndonaciones de alimentos.',
                        icon: Icons.handshake_rounded,
                        iconColor: const Color(0xFFFFE3D5),
                        iconForeground: AppColors.terracotta,
                      ),
                      const SizedBox(height: 10),
                      _buildRoleCard(
                        role: UserModel.roleBeneficiary,
                        title: 'Beneficiario',
                        description:
                            'Consulta promociones y\ndonaciones disponibles.',
                        icon: Icons.groups_rounded,
                        iconColor: const Color(0xFFE8F3C2),
                        iconForeground: AppColors.deepGreen,
                      ),
                      if (_errorMessage != null) ...[
                        const SizedBox(height: 12),
                        _buildErrorMessage(),
                      ],
                      const SizedBox(height: 22),
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          onPressed: _selectedRole == null || _isSaving
                              ? null
                              : _saveRole,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.deepGreen,
                            foregroundColor: AppColors.lightCream,
                            disabledBackgroundColor: AppColors.sand,
                            disabledForegroundColor: AppColors.warmGray,
                            shape: const StadiumBorder(),
                          ),
                          child: _isSaving
                              ? const SizedBox(
                                  height: 22,
                                  width: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: AppColors.lightCream,
                                  ),
                                )
                              : const Text(
                                  'Continuar',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    fontStyle: FontStyle.normal,
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMerchantFields() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _establishmentController,
          textCapitalization: TextCapitalization.words,
          decoration: _fieldDecoration(
            'Nombre del establecimiento',
            Icons.storefront_outlined,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _communityController,
          textCapitalization: TextCapitalization.words,
          decoration: _fieldDecoration(
            'Comunidad o sector',
            Icons.location_on_outlined,
          ),
        ),
      ],
    );
  }

  InputDecoration _fieldDecoration(String hint, IconData icon) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(icon, color: AppColors.darkCoffee),
      filled: true,
      fillColor: AppColors.lightCream,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: AppColors.sand.withValues(alpha: .6)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: AppColors.sand.withValues(alpha: .6)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: AppColors.deepGreen),
      ),
    );
  }

  Widget _buildRoleCard({
    required String role,
    required String title,
    required String description,
    required IconData icon,
    required Color iconColor,
    required Color iconForeground,
  }) {
    final isSelected = _selectedRole == role;
    return InkWell(
      onTap: _isSaving ? null : () => setState(() => _selectedRole = role),
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.lightCream,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? AppColors.deepGreen : AppColors.sand,
            width: isSelected ? 1.5 : 1,
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x12000000),
              blurRadius: 7,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: iconColor,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: iconForeground, size: 24),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      fontStyle: FontStyle.normal,
                      color: AppColors.darkCoffee,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    description,
                    style: const TextStyle(
                      fontSize: 13,
                      height: 1.15,
                      fontStyle: FontStyle.normal,
                      color: AppColors.darkCoffee,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              isSelected
                  ? Icons.check_circle_rounded
                  : Icons.radio_button_unchecked,
              color: isSelected ? AppColors.deepGreen : AppColors.darkCoffee,
              size: 23,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorMessage() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: .1),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.error.withValues(alpha: .35)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline_rounded, color: AppColors.error),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              _errorMessage!,
              style: const TextStyle(
                fontSize: 14,
                fontStyle: FontStyle.normal,
                color: AppColors.error,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RoleCornerDecorations extends StatelessWidget {
  const _RoleCornerDecorations();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Stack(
        children: [
          Positioned(top: -54, right: -58, child: _leaf(170)),
          Positioned(bottom: -70, left: -52, child: _leaf(175)),
        ],
      ),
    );
  }

  Widget _leaf(double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: const Color(0xFFDFF0A6).withValues(alpha: .78),
        borderRadius: const BorderRadius.only(
          topRight: Radius.circular(115),
          bottomLeft: Radius.circular(115),
        ),
      ),
    );
  }
}
