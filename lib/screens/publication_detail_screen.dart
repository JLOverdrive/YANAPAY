import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../models/publication_model.dart';
import '../models/user_model.dart';
import '../services/external_navigation_service.dart';
import '../theme/app_theme.dart';
import 'community_map_screen.dart';

class PublicationDetailScreen extends StatelessWidget {
  final PublicationModel publication;
  final UserModel user;

  const PublicationDetailScreen({
    super.key,
    required this.publication,
    required this.user,
  });

  bool get _hasLocation =>
      publication.latitude != null &&
      publication.longitude != null &&
      publication.latitude!.isFinite &&
      publication.longitude!.isFinite;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(title: const Text('Detalle de publicación')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: SizedBox(
              height: 220,
              child: publication.secureUrl == null
                  ? const ColoredBox(
                      color: Color(0xFFE7F0C6),
                      child: Center(
                        child: Icon(
                          Icons.shopping_basket_outlined,
                          color: AppColors.deepGreen,
                          size: 64,
                        ),
                      ),
                    )
                  : Image.network(
                      publication.secureUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => const ColoredBox(
                        color: Color(0xFFE7F0C6),
                        child: Center(
                          child: Icon(
                            Icons.broken_image_outlined,
                            color: AppColors.deepGreen,
                            size: 48,
                          ),
                        ),
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            publication.title,
            style: const TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.w700,
              color: AppColors.darkCoffee,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            _kindLabel,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              color: AppColors.deepGreen,
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _detailRow('Descripción', publication.description),
                  if (publication.products.trim().isNotEmpty) ...[
                    const Divider(height: 22),
                    _detailRow('Productos', publication.products),
                  ],
                  const Divider(height: 22),
                  _detailRow('Disponibilidad', _availability),
                  if (_responsible.trim().isNotEmpty) ...[
                    const Divider(height: 22),
                    _detailRow('Responsable o establecimiento', _responsible),
                  ],
                  if (publication.kind == PublicationModel.kindDiscount) ...[
                    const Divider(height: 22),
                    _detailRow('Oferta', _discountSummary),
                  ],
                  if (publication.locationLabel?.trim().isNotEmpty == true) ...[
                    const Divider(height: 22),
                    _detailRow('Ubicación', publication.locationLabel!),
                  ],
                ],
              ),
            ),
          ),
          if (_hasLocation) ...[
            const SizedBox(height: 14),
            SizedBox(
              height: 50,
              child: ElevatedButton.icon(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => CommunityMapScreen(
                      user: user,
                      initialLocation: LatLng(
                        publication.latitude!,
                        publication.longitude!,
                      ),
                      focusPublicationId: publication.id,
                    ),
                  ),
                ),
                icon: const Icon(Icons.map_outlined),
                label: const Text('Ver en el mapa'),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 50,
              child: OutlinedButton.icon(
                onPressed: () => _openNavigation(context),
                icon: const Icon(Icons.directions_outlined),
                label: const Text('Cómo llegar'),
              ),
            ),
          ],
        ],
      ),
    );
  }

  String get _kindLabel {
    switch (publication.kind) {
      case PublicationModel.kindDiscount:
        return 'Descuento';
      case PublicationModel.kindDirectDonation:
        return 'Donación directa';
      case PublicationModel.kindPrepaidSupplies:
        return 'Víveres prepagados';
      default:
        return 'Publicación comunitaria';
    }
  }

  String get _responsible => publication.merchantName.trim().isNotEmpty
      ? publication.merchantName
      : publication.authorName;

  String get _availability =>
      '${_statusLabel(publication.status)} · ${publication.quantityAvailable} disponibles';

  Widget _detailRow(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            color: AppColors.softCoffee,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        Text(value.isEmpty ? 'Sin información disponible.' : value),
      ],
    );
  }

  String get _discountSummary {
    final original = publication.originalPrice;
    final discounted = publication.discountPrice;
    final percent = publication.discountPercent;
    final values = <String>[];
    if (original != null) {
      values.add('Precio original: \$${original.toStringAsFixed(2)}');
    }
    if (discounted != null) {
      values.add('Precio con descuento: \$${discounted.toStringAsFixed(2)}');
    }
    if (percent != null) {
      values.add('Descuento: ${percent.toStringAsFixed(0)}%');
    }
    return values.isEmpty ? 'Sin información disponible.' : values.join('\n');
  }

  String _statusLabel(String status) {
    switch (status) {
      case PublicationModel.statusAvailable:
        return 'Disponible';
      case PublicationModel.statusPending:
        return 'Pendiente';
      case PublicationModel.statusExhausted:
        return 'Agotado';
      case PublicationModel.statusCancelled:
        return 'Eliminado; revisar y registrar nuevamente';
      case PublicationModel.statusRejected:
        return 'Rechazado';
      default:
        return status;
    }
  }

  Future<void> _openNavigation(BuildContext context) async {
    final opened = await ExternalNavigationService.openDirections(
      latitude: publication.latitude!,
      longitude: publication.longitude!,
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
