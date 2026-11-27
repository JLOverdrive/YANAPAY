import 'package:url_launcher/url_launcher.dart';

/// Abre una aplicación externa de navegación sin almacenar la ubicación del
/// usuario ni calcular rutas dentro de YANAPAY.
class ExternalNavigationService {
  ExternalNavigationService._();

  static Future<bool> openDirections({
    required double latitude,
    required double longitude,
  }) async {
    if (!latitude.isFinite ||
        !longitude.isFinite ||
        latitude < -90 ||
        latitude > 90 ||
        longitude < -180 ||
        longitude > 180) {
      return false;
    }

    final googleNavigation = Uri.parse(
      'google.navigation:q=$latitude,$longitude',
    );
    if (await launchUrl(
      googleNavigation,
      mode: LaunchMode.externalApplication,
    )) {
      return true;
    }

    final webNavigation = Uri.parse(
      'https://www.google.com/maps/dir/?api=1&destination=$latitude,$longitude',
    );
    return launchUrl(webNavigation, mode: LaunchMode.externalApplication);
  }
}
