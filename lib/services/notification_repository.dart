import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/notification_model.dart';
import '../models/publication_model.dart';

class NotificationRepository {
  final FirebaseFirestore _firestore;

  NotificationRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  Stream<List<NotificationModel>> watchForUser(String uid) {
    return _firestore
        .collection('notifications')
        .where('recipientUid', isEqualTo: uid)
        .snapshots()
        .map((snapshot) {
          final items = snapshot.docs
              .map(NotificationModel.fromFirestore)
              .toList();
          items.sort(
            (a, b) => (b.createdAt ?? DateTime(0)).compareTo(
              a.createdAt ?? DateTime(0),
            ),
          );
          return items;
        });
  }

  Stream<int> watchUnreadCount(String uid) {
    return watchForUser(uid)
        .map((items) => items.where((item) => !item.read).length);
  }

  Future<void> markAsRead({required String uid, required String id}) async {
    await _firestore.collection('notifications').doc(id).update({'read': true});
  }

  Future<PublicationModel?> getPublication(String publicationId) async {
    final snapshot = await _firestore
        .collection('publications')
        .doc(publicationId)
        .get();
    if (!snapshot.exists) return null;
    return PublicationModel.fromFirestore(snapshot);
  }
}
