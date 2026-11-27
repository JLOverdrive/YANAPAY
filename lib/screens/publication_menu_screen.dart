import 'package:material_ui/material_ui.dart';

import '../models/publication_model.dart';
import '../models/user_model.dart';
import '../theme/app_theme.dart';
import 'merchant_pending_contributions_screen.dart';
import 'prepaid_supply_form_screen.dart';
import 'publication_form_screen.dart';
import 'my_publications_screen.dart';
import 'donor_contributions_screen.dart';

/// Punto de entrada de las acciones de publicación según el rol.
class PublicationMenuScreen extends StatelessWidget {
  final UserModel user;

  const PublicationMenuScreen({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    final isMerchant = user.isMerchant;
    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        title: const Text('Publicar'),
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                isMerchant
                    ? '¿Qué deseas registrar?'
                    : 'Comparte con la comunidad',
                style: const TextStyle(
                  fontFamily: AppTheme.titleFontFamily,
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  fontStyle: FontStyle.normal,
                  color: AppColors.darkCoffee,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                isMerchant ? 'Elige una acción para tu comercio.' : 'Registra alimentos que ya dejaste pagados en un comercio.',
                style: const TextStyle(
                  fontSize: 16,
                  color: AppColors.softCoffee,
                ),
              ),
              const SizedBox(height: 22),
              if (isMerchant) ...[
                _ActionCard(
                  icon: Icons.local_offer_outlined,
                  title: 'Publicar producto con descuento',
                  description: 'Comparte una oferta de tu comercio.',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => PublicationFormScreen(
                        user: user,
                        kind: PublicationModel.kindDiscount,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                _ActionCard(
                  icon: Icons.shopping_basket_outlined,
                  title: 'Registrar víveres prepagados',
                  description:
                      'Registra alimentos recibidos en tu establecimiento.',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => PrepaidSupplyFormScreen(user: user),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                _ActionCard(
                  icon: Icons.fact_check_outlined,
                  title: 'Aportes por confirmar',
                  description: 'Revisa solicitudes pendientes de donantes.',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) =>
                          MerchantPendingContributionsScreen(user: user),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                _ActionCard(
                  icon: Icons.inventory_2_outlined,
                  title: 'Mis publicaciones',
                  description:
                      'Consulta y actualiza el estado de tus publicaciones.',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => MyPublicationsScreen(user: user),
                    ),
                  ),
                ),
              ] else if (user.isDonor) ...[
                _ActionCard(
                  icon: Icons.volunteer_activism_outlined,
                  title: 'Publicar donación directa',
                  description:
                      'Comparte alimentos que entregarás a la comunidad.',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => PublicationFormScreen(
                        user: user,
                        kind: PublicationModel.kindDirectDonation,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                _ActionCard(
                  icon: Icons.shopping_basket_outlined,
                  title: 'Registrar víveres prepagados',
                  description: 'Envía un aporte para que el comercio confirme su recepción.',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => PrepaidSupplyFormScreen(user: user),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                _ActionCard(
                  icon: Icons.history_outlined,
                  title: 'Mis aportes prepagados',
                  description: 'Consulta estados y reporta problemas.',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => DonorContributionsScreen(user: user),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                _ActionCard(
                  icon: Icons.inventory_2_outlined,
                  title: 'Mis publicaciones',
                  description: 'Consulta el historial de tus publicaciones.',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => MyPublicationsScreen(user: user),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  void _pending(BuildContext context, String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$feature se implementará en la siguiente fase.'),
        backgroundColor: AppColors.deepGreen,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final VoidCallback onTap;

  const _ActionCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.lightCream,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.sand),
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: const BoxDecoration(
                  color: Color(0xFFE8F3C2),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: AppColors.deepGreen, size: 25),
              ),
              const SizedBox(width: 14),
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
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: const TextStyle(
                        fontSize: 14,
                        fontStyle: FontStyle.normal,
                        color: AppColors.softCoffee,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.darkCoffee,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
