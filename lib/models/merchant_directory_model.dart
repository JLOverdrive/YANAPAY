import 'package:cloud_firestore/cloud_firestore.dart';

/// Datos mínimos y públicos de un establecimiento habilitado.
///
/// El documento usa como ID el UID real del comerciante, pero no expone su
/// correo ni otros datos privados del documento `users`.
class MerchantDirectoryModel {
  final String merchantUid;
  final String establishmentName;
  final String community;
  final bool isEnabled;
  final String address;
  final double? latitude;
  final double? longitude;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const MerchantDirectoryModel({
    required this.merchantUid,
    required this.establishmentName,
    required this.community,
    required this.isEnabled,
    this.address = '',
    this.latitude,
    this.longitude,
    this.createdAt,
    this.updatedAt,
  });

  String get id => merchantUid;
  bool get hasLocation => latitude != null && longitude != null;

  factory MerchantDirectoryModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> snapshot,
  ) {
    final data = snapshot.data() ?? <String, dynamic>{};
    DateTime? readTimestamp(Object? value) =>
        value is Timestamp ? value.toDate() : null;

    return MerchantDirectoryModel(
      merchantUid: data['merchantUid'] as String? ?? snapshot.id,
      establishmentName: data['establishmentName'] as String? ?? '',
      community: data['community'] as String? ?? '',
      isEnabled: data['isEnabled'] as bool? ?? false,
      address: data['address'] as String? ?? '',
      latitude: (data['latitude'] as num?)?.toDouble(),
      longitude: (data['longitude'] as num?)?.toDouble(),
      createdAt: readTimestamp(data['createdAt']),
      updatedAt: readTimestamp(data['updatedAt']),
    );
  }
}
