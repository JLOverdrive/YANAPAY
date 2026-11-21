import 'package:latlong2/latlong.dart';

/// Punto de referencia de la comunidad de Sisid para el primer encuadre del
/// mapa cuando todavía no existen coordenadas registradas.
class YanapayLocationDefaults {
  YanapayLocationDefaults._();

  static const LatLng sisid = LatLng(-2.5375284, -78.8943428);
  static const double sisidZoom = 13.0;
}
