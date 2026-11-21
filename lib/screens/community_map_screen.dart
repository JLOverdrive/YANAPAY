import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../constants/location_defaults.dart';
import '../models/merchant_directory_model.dart';
import '../models/publication_model.dart';
import '../models/user_model.dart';
import '../services/publication_repository.dart';
import '../theme/app_theme.dart';
import '../widgets/community_bottom_navigation.dart';
import 'community_home_screen.dart';
import 'profile_screen.dart';
import 'publication_menu_screen.dart';

/// Mapa comunitario basado en coordenadas reales guardadas en Firestore.
class CommunityMapScreen extends StatefulWidget {
  final UserModel user;

  const CommunityMapScreen({super.key, required this.user});

  @override
  State<CommunityMapScreen> createState() => _CommunityMapScreenState();
}

class _CommunityMapScreenState extends State<CommunityMapScreen> {
  final _repository = PublicationRepository();
  final _mapController = MapController();
  bool get _canPublish => widget.user.isMerchant || widget.user.isDonor;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(title: const Text('Mapa comunitario')),
      body: StreamBuilder<List<PublicationModel>>(
        stream: _repository.watchAvailableCommunity(),
        builder: (context, publicationsSnapshot) {
          if (publicationsSnapshot.hasError) {
            return _message('No se pudieron consultar las publicaciones.');
          }
          return StreamBuilder<List<MerchantDirectoryModel>>(
            stream: _repository.watchEnabledMerchantProfiles(),
            builder: (context, merchantsSnapshot) {
              if (merchantsSnapshot.hasError) {
                return _message(
                  'No se pudieron consultar los establecimientos.',
                );
              }
              if (publicationsSnapshot.connectionState ==
                      ConnectionState.waiting ||
                  merchantsSnapshot.connectionState ==
                      ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              return _buildMap(
                publicationsSnapshot.data ?? const [],
                merchantsSnapshot.data ?? const [],
              );
            },
          );
        },
      ),
      bottomNavigationBar: CommunityBottomNavigation(
        user: widget.user,
        currentIndex: _canPublish ? 2 : 1,
        onSelected: _onNavigationSelected,
      ),
    );
  }

  Widget _buildMap(
    List<PublicationModel> publications,
    List<MerchantDirectoryModel> merchants,
  ) {
    final markers = <Marker>[];
    for (final publication in publications) {
      final latitude = publication.latitude;
      final longitude = publication.longitude;
      if (latitude == null || longitude == null) continue;
      markers.add(
        Marker(
          point: LatLng(latitude, longitude),
          width: 46,
          height: 46,
          child: GestureDetector(
            onTap: () => _showPublication(publication),
            child: Icon(
              Icons.location_on_rounded,
              color: _publicationColor(publication.kind),
              size: 44,
            ),
          ),
        ),
      );
    }
    for (final merchant in merchants.where((item) => item.hasLocation)) {
      markers.add(
        Marker(
          point: LatLng(merchant.latitude!, merchant.longitude!),
          width: 44,
          height: 44,
          child: GestureDetector(
            onTap: () => _showMerchant(merchant),
            child: const Icon(
              Icons.storefront_rounded,
              color: AppColors.deepGreen,
              size: 38,
            ),
          ),
        ),
      );
    }

    final initialCenter = markers.isEmpty
        ? YanapayLocationDefaults.sisid
        : markers.first.point;
    final initialZoom = markers.isEmpty
        ? YanapayLocationDefaults.sisidZoom
        : 13.0;

    return Stack(
      children: [
        FlutterMap(
          mapController: _mapController,
          options: MapOptions(
            initialCenter: initialCenter,
            initialZoom: initialZoom,
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'ec.edu.tesa.yanapay',
            ),
            MarkerLayer(markers: markers),
            RichAttributionWidget(
              attributions: [
                TextSourceAttribution('OpenStreetMap contributors'),
              ],
            ),
          ],
        ),
        if (markers.isEmpty)
          Align(
            alignment: Alignment.topCenter,
            child: Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.lightCream.withValues(alpha: .94),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Text(
                'Todavía no hay ubicaciones válidas para mostrar.',
                textAlign: TextAlign.center,
              ),
            ),
          ),
        Positioned(
          right: 16,
          bottom: 24,
          child: FloatingActionButton.small(
            heroTag: 'community-map-location',
            backgroundColor: AppColors.lightCream,
            foregroundColor: AppColors.deepGreen,
            onPressed: _centerOnCurrentLocation,
            child: const Icon(Icons.my_location_rounded),
          ),
        ),
      ],
    );
  }

  Future<void> _centerOnCurrentLocation() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        throw 'Activa el GPS para buscar publicaciones cercanas.';
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied) {
        throw 'No se concedió permiso de ubicación.';
      }
      if (permission == LocationPermission.deniedForever) {
        throw 'El permiso está bloqueado desde Ajustes de Android.';
      }
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 15),
        ),
      );
      _mapController.move(LatLng(position.latitude, position.longitude), 14);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(error.toString()),
            backgroundColor: AppColors.deepGreen,
          ),
        );
      }
    }
  }

  Widget _message(String text) => Center(
    child: Padding(padding: const EdgeInsets.all(24), child: Text(text)),
  );

  Color _publicationColor(String kind) {
    switch (kind) {
      case PublicationModel.kindDiscount:
        return AppColors.terracotta;
      case PublicationModel.kindDirectDonation:
        return AppColors.deepGreen;
      default:
        return AppColors.corn;
    }
  }

  void _showPublication(PublicationModel item) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.lightCream,
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              item.title,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppColors.darkCoffee,
              ),
            ),
            const SizedBox(height: 6),
            Text(item.description),
            const SizedBox(height: 8),
            Text(
              'Disponible: ${item.quantityAvailable}',
              style: const TextStyle(
                color: AppColors.deepGreen,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showMerchant(MerchantDirectoryModel merchant) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.lightCream,
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              merchant.establishmentName,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppColors.darkCoffee,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              merchant.address.isEmpty ? merchant.community : merchant.address,
            ),
          ],
        ),
      ),
    );
  }

  void _onNavigationSelected(int index) {
    final profileIndex = _canPublish ? 3 : 2;
    if (index == profileIndex) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => ProfileScreen(user: widget.user)),
      );
    } else if (_canPublish && index == 1) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => PublicationMenuScreen(user: widget.user),
        ),
      );
    } else if (index == 0) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => CommunityHomeScreen(user: widget.user),
        ),
      );
    }
  }
}
