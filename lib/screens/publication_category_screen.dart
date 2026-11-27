import 'package:material_ui/material_ui.dart';

import '../models/publication_model.dart';
import '../models/user_model.dart';
import '../services/external_navigation_service.dart';
import '../services/publication_repository.dart';
import '../theme/app_theme.dart';
import 'publication_detail_screen.dart';

class PublicationCategoryScreen extends StatelessWidget {
  final UserModel user;
  final String title;
  final String? kind;

  const PublicationCategoryScreen({
    super.key,
    required this.user,
    required this.title,
    this.kind,
  });

  @override
  Widget build(BuildContext context) {
    final repository = PublicationRepository();
    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(title: Text(title)),
      body: StreamBuilder<List<PublicationModel>>(
        stream: repository.watchAvailableCommunity(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return _emptyState('No se pudieron consultar las publicaciones.');
          }
          final items = (snapshot.data ?? const <PublicationModel>[])
              .where((item) => kind == null || item.kind == kind)
              .toList(growable: false);
          if (items.isEmpty) {
            return _emptyState(
              'Todavía no hay publicaciones disponibles en esta categoría.',
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final item = items[index];
              return _PublicationCategoryCard(
                item: item,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) =>
                        PublicationDetailScreen(publication: item, user: user),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _emptyState(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.volunteer_activism_outlined,
              color: AppColors.deepGreen,
              size: 48,
            ),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

class _PublicationCategoryCard extends StatelessWidget {
  final PublicationModel item;
  final VoidCallback onTap;

  const _PublicationCategoryCard({required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final place = item.merchantName.trim().isEmpty
        ? 'Aporte comunitario'
        : item.merchantName;
    return Material(
      color: AppColors.lightCream,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: SizedBox(
                  width: 92,
                  height: 92,
                  child: item.secureUrl == null
                      ? const ColoredBox(
                          color: Color(0xFFE7F0C6),
                          child: Icon(
                            Icons.shopping_basket_outlined,
                            color: AppColors.deepGreen,
                          ),
                        )
                      : Image.network(item.secureUrl!, fit: BoxFit.cover),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      place,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: AppColors.softCoffee),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      'Disponible · ${item.quantityAvailable}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: AppColors.deepGreen,
                      ),
                    ),
                    if (item.kind == PublicationModel.kindDiscount &&
                        item.discountPrice != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        '\$${item.discountPrice!.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppColors.deepGreen,
                        ),
                      ),
                    ],
                    if (_hasValidLocation(item)) ...[
                      const SizedBox(height: 8),
                      OutlinedButton.icon(
                        onPressed: () => _openDirections(context, item),
                        icon: const Icon(Icons.directions_outlined, size: 16),
                        label: const Text('Cómo llegar'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.deepGreen,
                          side: BorderSide(
                            color: AppColors.deepGreen.withValues(alpha: .55),
                          ),
                          minimumSize: const Size(0, 34),
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          textStyle: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                          shape: const StadiumBorder(),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded),
            ],
          ),
        ),
      ),
    );
  }

  bool _hasValidLocation(PublicationModel item) {
    final latitude = item.latitude;
    final longitude = item.longitude;
    return latitude != null &&
        longitude != null &&
        latitude.isFinite &&
        longitude.isFinite &&
        latitude >= -90 &&
        latitude <= 90 &&
        longitude >= -180 &&
        longitude <= 180;
  }

  Future<void> _openDirections(
    BuildContext context,
    PublicationModel item,
  ) async {
    final opened = await ExternalNavigationService.openDirections(
      latitude: item.latitude!,
      longitude: item.longitude!,
    );
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No hay una aplicación de navegación disponible.'),
        ),
      );
    }
  }
}
