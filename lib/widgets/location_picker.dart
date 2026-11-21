import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../constants/location_defaults.dart';
import '../theme/app_theme.dart';

/// Selector puntual de coordenadas. No mantiene seguimiento GPS continuo.
class LocationPicker extends StatefulWidget {
  final LatLng? initialLocation;
  final ValueChanged<LatLng> onChanged;
  final ValueChanged<String>? onError;
  final double height;

  const LocationPicker({
    super.key,
    this.initialLocation,
    required this.onChanged,
    this.onError,
    this.height = 300,
  });

  @override
  State<LocationPicker> createState() => _LocationPickerState();
}

class _LocationPickerState extends State<LocationPicker> {
  LatLng? _selected;
  bool _loadingCurrentLocation = false;

  @override
  void initState() {
    super.initState();
    _selected = widget.initialLocation;
    debugPrint(
      '[YANAPAY LOCATION] selector init: '
      'initial=${_formatLocation(_selected)}',
    );
  }

  Future<void> _useCurrentLocation() async {
    if (_loadingCurrentLocation) return;
    debugPrint('[YANAPAY LOCATION] current location requested');
    setState(() => _loadingCurrentLocation = true);
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        throw 'Activa el GPS para utilizar tu ubicación actual.';
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied) {
        throw 'No se concedió permiso de ubicación.';
      }
      if (permission == LocationPermission.deniedForever) {
        throw 'El permiso está bloqueado. Actívalo desde Ajustes de Android.';
      }
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 15),
        ),
      );
      final location = LatLng(position.latitude, position.longitude);
      debugPrint(
        '[YANAPAY LOCATION] current location received: '
        '${_formatLocation(location)}',
      );
      _setLocation(location);
    } catch (error) {
      debugPrint('[YANAPAY LOCATION] current location error: $error');
      widget.onError?.call(error.toString());
    } finally {
      if (mounted) setState(() => _loadingCurrentLocation = false);
    }
  }

  void _setLocation(LatLng location) {
    if (!_isValidLocation(location)) {
      const message = 'La ubicación recibida no es válida.';
      debugPrint('[YANAPAY LOCATION] invalid point ignored');
      widget.onError?.call(message);
      return;
    }
    debugPrint(
      '[YANAPAY LOCATION] point selected: ${_formatLocation(location)}',
    );
    setState(() => _selected = location);
    widget.onChanged(location);
  }

  bool _isValidLocation(LatLng location) {
    return location.latitude.isFinite &&
        location.longitude.isFinite &&
        location.latitude >= -90 &&
        location.latitude <= 90 &&
        location.longitude >= -180 &&
        location.longitude <= 180;
  }

  String _formatLocation(LatLng? location) => location == null
      ? 'none'
      : '${location.latitude.toStringAsFixed(5)},${location.longitude.toStringAsFixed(5)}';

  Widget _buildMap(LatLng center) {
    try {
      return FlutterMap(
        options: MapOptions(
          initialCenter: center,
          initialZoom: _selected == null
              ? YanapayLocationDefaults.sisidZoom
              : 15,
          onMapReady: () => debugPrint('[YANAPAY LOCATION] map ready'),
          onTap: (_, point) => _setLocation(point),
        ),
        children: [
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName: 'ec.edu.tesa.yanapay',
          ),
          if (_selected != null)
            MarkerLayer(
              markers: [
                Marker(
                  point: _selected!,
                  width: 44,
                  height: 44,
                  child: const Icon(
                    Icons.location_on_rounded,
                    color: AppColors.deepGreen,
                    size: 42,
                  ),
                ),
              ],
            ),
          RichAttributionWidget(
            attributions: [TextSourceAttribution('OpenStreetMap contributors')],
          ),
        ],
      );
    } catch (error, stackTrace) {
      debugPrint('[YANAPAY LOCATION] map build error: $error');
      debugPrintStack(stackTrace: stackTrace);
      return _mapErrorView('No se pudo construir el mapa. Intenta de nuevo.');
    }
  }

  Widget _mapErrorView(String message) {
    return Container(
      color: AppColors.sand.withValues(alpha: .35),
      alignment: Alignment.center,
      padding: const EdgeInsets.all(16),
      child: Text(message, textAlign: TextAlign.center),
    );
  }

  @override
  Widget build(BuildContext context) {
    final center = _selected ?? YanapayLocationDefaults.sisid;
    debugPrint(
      '[YANAPAY LOCATION] selector build: '
      'center=${_formatLocation(center)}, selected=${_selected != null}',
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: SizedBox(height: widget.height, child: _buildMap(center)),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: Text(
                _selected == null
                    ? 'Toca el mapa para seleccionar un punto.'
                    : 'Punto seleccionado: ${_selected!.latitude.toStringAsFixed(5)}, ${_selected!.longitude.toStringAsFixed(5)}',
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.softCoffee,
                ),
              ),
            ),
            SizedBox(
              width: 124,
              child: OutlinedButton.icon(
                onPressed: _loadingCurrentLocation ? null : _useCurrentLocation,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 52),
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                ),
                icon: _loadingCurrentLocation
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.my_location_rounded, size: 18),
                label: const Text('Usar actual'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
