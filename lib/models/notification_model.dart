import 'package:cloud_firestore/cloud_firestore.dart';

class NotificationModel {
  final String id;
  final String title;
  final String message;
  final String? type;
  final String? publicationId;
  final bool read;
  final DateTime? createdAt;

  const NotificationModel({
    required this.id,
    required this.title,
    required this.message,
    required this.read,
    this.type,
    this.publicationId,
    this.createdAt,
  });

  factory NotificationModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> snapshot,
  ) {
    final data = snapshot.data() ?? <String, dynamic>{};
    final timestamp = data['createdAt'];
    return NotificationModel(
      id: snapshot.id,
      title: data['title'] as String? ?? 'YANAPAY',
      message: data['message'] as String? ?? '',
      type: data['type'] as String?,
      publicationId: data['publicationId'] as String?,
      read: data['read'] as bool? ?? false,
      createdAt: timestamp is Timestamp ? timestamp.toDate() : null,
    );
  }
}
