/// Resultado mínimo de una subida aceptada por Cloudinary.
class CloudinaryUploadResult {
  final String secureUrl;
  final String publicId;

  const CloudinaryUploadResult({
    required this.secureUrl,
    required this.publicId,
  });

  factory CloudinaryUploadResult.fromJson(Map<String, dynamic> data) {
    final secureUrl = data['secure_url'];
    final publicId = data['public_id'];
    if (secureUrl is! String ||
        secureUrl.trim().isEmpty ||
        publicId is! String ||
        publicId.trim().isEmpty) {
      throw 'Cloudinary no devolvió los datos mínimos de la imagen.';
    }

    return CloudinaryUploadResult(
      secureUrl: secureUrl.trim(),
      publicId: publicId.trim(),
    );
  }
}
