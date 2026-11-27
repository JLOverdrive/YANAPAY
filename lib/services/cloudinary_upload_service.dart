import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/cloudinary_upload_result.dart';
import 'auth_service.dart';

/// Parámetros firmados devueltos por el Worker para una subida.
/// No contiene ni expone el secreto de Cloudinary.
class CloudinaryUploadSignature {
  final String cloudName;
  final String apiKey;
  final String uploadPreset;
  final int timestamp;
  final String signature;

  const CloudinaryUploadSignature({
    required this.cloudName,
    required this.apiKey,
    required this.uploadPreset,
    required this.timestamp,
    required this.signature,
  });
}

/// Cliente de la API de firmas desplegada en Cloudflare Workers.
/// El servicio solicita la firma y ejecuta la subida multipart firmada.
class CloudinaryUploadService {
  static const String _signUploadUrl =
      'https://yanapay-imagenes-api.eljoseperez22p.workers.dev/sign-upload';
  static const Duration _requestTimeout = Duration(seconds: 15);
  static const bool _emulatorMode = bool.fromEnvironment(
    'YANAPAY_USE_FIREBASE_EMULATORS',
    defaultValue: false,
  );

  final AuthService _authService;
  final http.Client _client;

  CloudinaryUploadService({AuthService? authService, http.Client? client})
    : _authService = authService ?? AuthService(),
      _client = client ?? http.Client();

  /// Solicita al Worker los parámetros firmados para una subida de imagen.
  Future<CloudinaryUploadSignature> requestUploadSignature() async {
    if (_emulatorMode) {
      throw 'Las cargas de imágenes están desactivadas en el entorno de emuladores.';
    }
    final token = await _authService.getFreshIdToken();

    http.Response response;
    try {
      response = await _client
          .post(
            Uri.parse(_signUploadUrl),
            headers: <String, String>{
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
          )
          .timeout(_requestTimeout);
    } on TimeoutException {
      throw 'La solicitud de firma tardó demasiado. Inténtalo de nuevo.';
    } on SocketException {
      throw 'No se pudo conectar con el servicio de imágenes.';
    } on http.ClientException {
      throw 'No se pudo conectar con el servicio de imágenes.';
    }

    if (response.statusCode == 401) {
      throw 'La sesión no es válida o expiró. Inicia sesión nuevamente.';
    }
    if (response.statusCode == 403) {
      throw 'Tu usuario no tiene permisos para subir fotografías.';
    }
    if (response.statusCode >= 500 && response.statusCode <= 599) {
      throw 'El servicio de imágenes no está disponible. Inténtalo más tarde.';
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw 'El servicio de imágenes respondió con HTTP ${response.statusCode}.';
    }

    final decoded = _decodeJson(response.body);
    return CloudinaryUploadSignature(
      cloudName: _requiredString(decoded, 'cloud_name'),
      apiKey: _requiredString(decoded, 'api_key'),
      uploadPreset: _requiredString(decoded, 'upload_preset'),
      timestamp: _requiredTimestamp(decoded['timestamp']),
      signature: _requiredString(decoded, 'signature'),
    );
  }

  /// Solicita una firma y sube una imagen a Cloudinary.
  ///
  /// Solo envía los parámetros entregados por el Worker y el archivo. No
  /// añade carpeta ni otros parámetros que necesitarían otra firma.
  Future<CloudinaryUploadResult> uploadImage(File imageFile) async {
    if (!await imageFile.exists()) {
      throw 'La fotografía seleccionada ya no está disponible.';
    }
    if (await imageFile.length() == 0) {
      throw 'La fotografía seleccionada está vacía.';
    }

    final signed = await requestUploadSignature();
    final uploadUrl = Uri.parse(
      'https://api.cloudinary.com/v1_1/${signed.cloudName}/image/upload',
    );
    final request = http.MultipartRequest('POST', uploadUrl)
      ..fields.addAll({
        'api_key': signed.apiKey,
        'timestamp': signed.timestamp.toString(),
        'signature': signed.signature,
        'upload_preset': signed.uploadPreset,
      });

    try {
      request.files.add(
        await http.MultipartFile.fromPath('file', imageFile.path),
      );
      final response = await _client.send(request).timeout(_requestTimeout);
      final body = await response.stream.bytesToString();
      if (response.statusCode < 200 || response.statusCode >= 300) {
        if (response.statusCode >= 500) {
          throw 'Cloudinary no está disponible. Inténtalo más tarde.';
        }
        throw 'Cloudinary rechazó la fotografía (HTTP ${response.statusCode}).';
      }

      final decoded = _decodeJson(body);
      return CloudinaryUploadResult.fromJson(decoded);
    } on TimeoutException {
      throw 'La subida tardó demasiado. Inténtalo de nuevo.';
    } on SocketException {
      throw 'No se pudo conectar con Cloudinary.';
    } on http.ClientException {
      throw 'No se pudo conectar con Cloudinary.';
    }
  }

  Map<String, dynamic> _decodeJson(String body) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) return decoded;
    } on FormatException {
      // Se traduce abajo a un error sin exponer contenido de la respuesta.
    }
    throw 'El servicio de imágenes devolvió una respuesta inválida.';
  }

  String _requiredString(Map<String, dynamic> data, String key) {
    final value = data[key];
    if (value is String && value.trim().isNotEmpty) return value.trim();
    throw 'La respuesta de firma no contiene "$key" correctamente.';
  }

  int _requiredTimestamp(Object? value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) {
      final parsed = int.tryParse(value);
      if (parsed != null) return parsed;
    }
    throw 'La respuesta de firma no contiene "timestamp" correctamente.';
  }

  void dispose() => _client.close();
}
