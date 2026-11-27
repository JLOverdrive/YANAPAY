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
import 'publication_detail_screen.dart';
import 'publication_menu_screen.dart';

/// Mapa comunitario basado en coordenadas reales guardadas en Firestore.
class CommunityMapScreen extends StatefulWidget {
  final UserModel user;
  final LatLng? initialLocation;
  final String? focusPublicationId;

  const CommunityMapScreen({
    super.key,
    required this.user,
    this.initialLocation,
    this.focusPublicationId,
  });

  @override
  State<CommunityMapScreen> createState() => _CommunityMapScreenState();
}

enum _MapFilter { all, promotions, donations, businesses }

class _CommunityMapScreenState extends State<CommunityMapScreen> {
  final _repository = PublicationRepository();
  final _mapController = MapController();
  LatLng? _currentLocation;
  _MapFilter _selectedFilter = _MapFilter.all;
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
              final publications = publicationsSnapshot.data ?? const [];
              final merchants = merchantsSnapshot.data ?? const [];
              return _buildMap(
                _filterPublications(publications),
                _filterMerchants(merchants),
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
    final publicationGroups = <String, List<PublicationModel>>{};
    for (final publication in publications) {
      final latitude = publication.latitude;
      final longitude = publication.longitude;
      if (latitude == null ||
          longitude == null ||
          !latitude.isFinite ||
          !longitude.isFinite) {
        continue;
      }
      final key =
          '${latitude.toStringAsFixed(6)},${longitude.toStringAsFixed(6)}';
      publicationGroups.putIfAbsent(key, () => []).add(publication);
    }
    for (final group in publicationGroups.values) {
      final publication = group.first;
      final isFocused =
          widget.focusPublicationId != null &&
          group.any((item) => item.id == widget.focusPublicationId);
      markers.add(
        Marker(
          point: LatLng(publication.latitude!, publication.longitude!),
          width: isFocused ? 54 : 46,
          height: isFocused ? 54 : 46,
          child: GestureDetector(
            onTap: () => group.length == 1
                ? _showPublication(publication)
                : _showPublicationGroup(group),
            child: Icon(
              Icons.location_on_rounded,
              color: _publicationColor(publication.kind),
              size: isFocused ? 52 : 44,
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

    final initialCenter =
        widget.initialLocation ??
        (markers.isEmpty ? YanapayLocationDefaults.sisid : markers.first.point);
    final initialZoom = widget.initialLocation != null
        ? 16.0
        : (markers.isEmpty ? YanapayLocationDefaults.sisidZoom : 13.0);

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
            if (_currentLocation != null)
              MarkerLayer(
                markers: [
                  Marker(
                    point: _currentLocation!,
                    width: 34,
                    height: 34,
                    child: const Stack(
                      alignment: Alignment.center,
                      children: [
                        Icon(
                          Icons.accessibility_new_rounded,
                          color: Colors.white,
                          size: 32,
                        ),
                        Icon(
                          Icons.accessibility_new_rounded,
                          color: Colors.blue,
                          size: 27,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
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
          bottom: 78,
          child: FloatingActionButton.small(
            heroTag: 'community-map-location',
            backgroundColor: AppColors.lightCream,
            foregroundColor: AppColors.deepGreen,
            onPressed: _centerOnCurrentLocation,
            child: const Icon(Icons.my_location_rounded),
          ),
        ),
        Positioned(left: 12, right: 12, bottom: 12, child: _buildFilterBar()),
      ],
    );
  }

  List<PublicationModel> _filterPublications(
    List<PublicationModel> publications,
  ) {
    switch (_selectedFilter) {
      case _MapFilter.promotions:
        return publications
            .where((item) => item.kind == PublicationModel.kindDiscount)
            .toList(growable: false);
      case _MapFilter.donations:
        return publications
            .where((item) => item.kind == PublicationModel.kindDirectDonation)
            .toList(growable: false);
      case _MapFilter.businesses:
      case _MapFilter.all:
        return _selectedFilter == _MapFilter.businesses
            ? const []
            : publications;
    }
  }

  List<MerchantDirectoryModel> _filterMerchants(
    List<MerchantDirectoryModel> merchants,
  ) {
    return _selectedFilter == _MapFilter.promotions ||
            _selectedFilter == _MapFilter.donations
        ? const []
        : merchants;
  }

  Widget _buildFilterBar() {
    final filters = [
      (_MapFilter.all, 'Todos', Icons.layers_outlined),
      (_MapFilter.promotions, 'Promociones', Icons.sell_outlined),
      (_MapFilter.donations, 'Donaciones', Icons.volunteer_activism_outlined),
      (_MapFilter.businesses, 'Negocios', Icons.storefront_outlined),
    ];
    return Material(
      color: AppColors.lightCream.withValues(alpha: .96),
      borderRadius: BorderRadius.circular(18),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
        child: Row(
          children: filters
              .map(
                (filter) => Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () => setState(() => _selectedFilter = filter.$1),
                    child: Container(
                      decoration: BoxDecoration(
                        color: _selectedFilter == filter.$1
                            ? AppColors.deepGreen
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            filter.$3,
                            size: 19,
                            color: _selectedFilter == filter.$1
                                ? AppColors.lightCream
                                : AppColors.deepGreen,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            filter.$2,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: _selectedFilter == filter.$1
                                  ? AppColors.lightCream
                                  : AppColors.darkCoffee,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              )
              .toList(),
        ),
      ),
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
      final location = LatLng(position.latitude, position.longitude);
      if (!mounted) return;
      setState(() {
        _currentLocation = location;
      });
      _mapController.move(location, 14);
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

  Future<void> _showPublication(PublicationModel item) async {
    final openDetail = await showModalBottomSheet<bool>(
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
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Ver detalle'),
              ),
            ),
          ],
        ),
      ),
    );
    if (openDetail == true && mounted) _openPublicationDetail(item);
  }

  Future<void> _showPublicationGroup(List<PublicationModel> items) async {
    final selected = await showModalBottomSheet<PublicationModel>(
      context: context,
      backgroundColor: AppColors.lightCream,
      builder: (sheetContext) => SafeArea(
        child: ListView.separated(
          shrinkWrap: true,
          padding: const EdgeInsets.all(16),
          itemCount: items.length,
          separatorBuilder: (_, _) => const SizedBox(height: 8),
          itemBuilder: (_, index) {
            final item = items[index];
            return ListTile(
              tileColor: AppColors.cream,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              title: Text(item.title),
              subtitle: Text(
                '${_kindLabel(item.kind)} · ${item.quantityAvailable} disponibles',
              ),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => Navigator.pop(sheetContext, item),
            );
          },
        ),
      ),
    );
    if (selected != null && mounted) _openPublicationDetail(selected);
  }

  void _openPublicationDetail(PublicationModel item) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) =>
            PublicationDetailScreen(publication: item, user: widget.user),
      ),
    );
  }

  String _kindLabel(String kind) {
    switch (kind) {
      case PublicationModel.kindDiscount:
        return 'Descuento';
      case PublicationModel.kindDirectDonation:
        return 'Donación directa';
      default:
        return 'Víveres prepagados';
    }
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
