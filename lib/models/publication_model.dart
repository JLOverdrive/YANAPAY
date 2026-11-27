import 'package:cloud_firestore/cloud_firestore.dart';

/// Tipos de publicaciones que comparten la colección `publications`.
class PublicationModel {
  static const String kindPrepaidSupplies = 'prepaid_supplies';
  static const String kindDiscount = 'discount';
  static const String kindDirectDonation = 'direct_donation';

  static const String sourceDonor = 'donor_registered';
  static const String sourceMerchant = 'merchant_declared';

  static const String statusPending = 'pending';
  static const String statusAvailable = 'available';
  static const String statusExhausted = 'exhausted';
  static const String statusCancelled = 'cancelled';
  // Conservado únicamente para poder leer registros históricos.
  static const String statusRejected = 'rejected';

  final String id;
  final String kind;
  final String source;
  final String authorUid;
  final String authorName;
  final String merchantUid;
  final String merchantName;
  final String title;
  final String products;
  final int quantityInitial;
  final int quantityAvailable;
  final String description;
  final double? originalPrice;
  final double? discountPrice;
  final double? discountPercent;
  final String? locationLabel;
  final double? latitude;
  final double? longitude;
  final String? secureUrl;
  final String? publicId;
  final String status;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DateTime? confirmedAt;
  final String? confirmedByUid;
  final DateTime? rejectedAt;
  final String? rejectedByUid;
  final DateTime? exhaustedAt;
  final DateTime? cancelledAt;
  final String? cancelledByUid;
  final String? rejectionReason;
  final List<Map<String, dynamic>> history;

  const PublicationModel({
    required this.id,
    required this.kind,
    required this.source,
    required this.authorUid,
    required this.authorName,
    required this.merchantUid,
    required this.merchantName,
    required this.title,
    required this.products,
    required this.quantityInitial,
    required this.quantityAvailable,
    required this.description,
    this.originalPrice,
    this.discountPrice,
    this.discountPercent,
    this.locationLabel,
    this.latitude,
    this.longitude,
    required this.status,
    this.secureUrl,
    this.publicId,
    this.createdAt,
    this.updatedAt,
    this.confirmedAt,
    this.confirmedByUid,
    this.rejectedAt,
    this.rejectedByUid,
    this.exhaustedAt,
    this.cancelledAt,
    this.cancelledByUid,
    this.rejectionReason,
    this.history = const [],
  });

  factory PublicationModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> snapshot,
  ) {
    final data = snapshot.data() ?? <String, dynamic>{};
    DateTime? readTimestamp(Object? value) =>
        value is Timestamp ? value.toDate() : null;
    final rawHistory = data['history'];
    final history = rawHistory is List
        ? rawHistory
              .whereType<Map>()
              .map((entry) => Map<String, dynamic>.from(entry))
              .toList(growable: false)
        : const <Map<String, dynamic>>[];

    return PublicationModel(
      id: snapshot.id,
      kind: data['kind'] as String? ?? '',
      source: data['source'] as String? ?? '',
      authorUid: data['authorUid'] as String? ?? '',
      authorName: data['authorName'] as String? ?? '',
      merchantUid: data['merchantUid'] as String? ?? '',
      merchantName: data['merchantName'] as String? ?? '',
      title: data['title'] as String? ?? '',
      products: data['products'] as String? ?? '',
      quantityInitial: (data['quantityInitial'] as num?)?.toInt() ?? 0,
      quantityAvailable: (data['quantityAvailable'] as num?)?.toInt() ?? 0,
      description: data['description'] as String? ?? '',
      originalPrice: (data['originalPrice'] as num?)?.toDouble(),
      discountPrice: (data['discountPrice'] as num?)?.toDouble(),
      discountPercent: (data['discountPercent'] as num?)?.toDouble(),
      locationLabel: data['locationLabel'] as String?,
      latitude: (data['latitude'] as num?)?.toDouble(),
      longitude: (data['longitude'] as num?)?.toDouble(),
      secureUrl: data['secureUrl'] as String?,
      publicId: data['publicId'] as String?,
      status: data['status'] as String? ?? statusPending,
      createdAt: readTimestamp(data['createdAt']),
      updatedAt: readTimestamp(data['updatedAt']),
      confirmedAt: readTimestamp(data['confirmedAt']),
      confirmedByUid: data['confirmedByUid'] as String?,
      rejectedAt: readTimestamp(data['rejectedAt']),
      rejectedByUid: data['rejectedByUid'] as String?,
      exhaustedAt: readTimestamp(data['exhaustedAt']),
      cancelledAt: readTimestamp(data['cancelledAt']),
      cancelledByUid: data['cancelledByUid'] as String?,
      rejectionReason: data['rejectionReason'] as String?,
      history: history,
    );
  }
}
