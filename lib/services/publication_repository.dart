import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/merchant_directory_model.dart';
import '../models/publication_model.dart';
import '../models/user_model.dart';

/// Acceso centralizado a publicaciones y aportes prepagados.
/// La colección propuesta para todos los tipos es `publications`.
class PublicationRepository {
  final FirebaseFirestore _firestore;

  PublicationRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _collection =>
      _firestore.collection('publications');

  CollectionReference<Map<String, dynamic>> get _merchantProfiles =>
      _firestore.collection('merchant_profiles');

  /// Consulta únicamente documentos públicos del directorio. Nunca enumera
  /// `users`, que contiene correo y otros datos privados.
  Stream<List<MerchantDirectoryModel>> watchEnabledMerchantProfiles() {
    return _merchantProfiles
        .where('isEnabled', isEqualTo: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(MerchantDirectoryModel.fromFirestore)
              .where((merchant) => merchant.isEnabled)
              .toList(growable: false),
        );
  }

  Future<List<MerchantDirectoryModel>> getEnabledMerchantProfiles({
    bool requireLocation = false,
  }) async {
    final snapshot = await _merchantProfiles
        .where('isEnabled', isEqualTo: true)
        .get();
    final merchants = snapshot.docs
        .map(MerchantDirectoryModel.fromFirestore)
        .where((merchant) => merchant.isEnabled)
        .toList(growable: false);
    if (!requireLocation) return merchants;
    return merchants
        .where((merchant) => merchant.hasLocation)
        .toList(growable: false);
  }

  Future<MerchantDirectoryModel?> getMerchantProfile(String merchantUid) async {
    final directReference = _merchantProfiles.doc(merchantUid);
    final directSnapshot = await directReference.get();
    if (directSnapshot.exists) {
      return MerchantDirectoryModel.fromFirestore(directSnapshot);
    }

    // Compatibilidad con registros antiguos cuyo ID no era el UID, sin
    // consultar ni exponer la colección privada `users`.
    final legacySnapshot = await _merchantProfiles
        .where('merchantUid', isEqualTo: merchantUid)
        .where('isEnabled', isEqualTo: true)
        .limit(1)
        .get();
    return legacySnapshot.docs.isEmpty
        ? null
        : MerchantDirectoryModel.fromFirestore(legacySnapshot.docs.first);
  }

  Future<DocumentReference<Map<String, dynamic>>> _merchantProfileReference(
    String merchantUid,
  ) async {
    final directReference = _merchantProfiles.doc(merchantUid);
    final directSnapshot = await directReference.get();
    if (directSnapshot.exists) return directReference;

    final legacySnapshot = await _merchantProfiles
        .where('merchantUid', isEqualTo: merchantUid)
        .where('isEnabled', isEqualTo: true)
        .limit(1)
        .get();
    return legacySnapshot.docs.isEmpty
        ? directReference
        : legacySnapshot.docs.first.reference;
  }

  /// Permite al comerciante mantener su ficha pública usando su propio UID.
  /// No permite crear una ficha atribuida a otra cuenta.
  Future<void> upsertOwnMerchantProfile({
    required UserModel merchant,
    required String establishmentName,
    required String community,
    required bool isEnabled,
    String address = '',
    double? latitude,
    double? longitude,
  }) async {
    if (!merchant.isMerchant || merchant.status != UserModel.statusActive) {
      throw 'Solo un comerciante activo puede administrar un establecimiento.';
    }
    if (establishmentName.trim().isEmpty || community.trim().isEmpty) {
      throw 'El nombre y la comunidad del establecimiento son obligatorios.';
    }
    if ((latitude == null) != (longitude == null)) {
      throw 'La ubicación debe incluir latitud y longitud.';
    }

    final reference = await _merchantProfileReference(merchant.id);
    final existing = await reference.get();
    final data = <String, dynamic>{
      'merchantUid': merchant.id,
      'establishmentName': establishmentName.trim(),
      'community': community.trim(),
      'address': address.trim(),
      'hasLocation': latitude != null && longitude != null,
      'isEnabled': isEnabled,
      'updatedAt': FieldValue.serverTimestamp(),
    };
    if (latitude != null && longitude != null) {
      data['latitude'] = latitude;
      data['longitude'] = longitude;
    }
    if (!existing.exists) data['createdAt'] = FieldValue.serverTimestamp();
    await reference.set(data, SetOptions(merge: true));
  }

  Future<String> createPrepaidContribution({
    required UserModel author,
    required String merchantUid,
    required String merchantName,
    required String source,
    required String title,
    required String products,
    required int quantity,
    required String description,
    String? secureUrl,
    String? publicId,
    double? latitude,
    double? longitude,
    String locationLabel = '',
  }) async {
    if (!author.hasRole ||
        author.status != UserModel.statusActive ||
        merchantUid.trim().isEmpty ||
        merchantName.trim().isEmpty) {
      throw 'El usuario o comercio asociado no es válido.';
    }
    if (source != PublicationModel.sourceDonor &&
        source != PublicationModel.sourceMerchant) {
      throw 'El origen del aporte no es válido.';
    }
    if (source == PublicationModel.sourceDonor && !author.isDonor) {
      throw 'Solo un donante puede registrar este tipo de aporte.';
    }
    if (source == PublicationModel.sourceMerchant &&
        (!author.isMerchant || merchantUid != author.id)) {
      throw 'Solo el comerciante asociado puede registrar este aporte.';
    }

    if (source == PublicationModel.sourceMerchant) {
      final profile = await getMerchantProfile(author.id);
      latitude = profile?.latitude;
      longitude = profile?.longitude;
      locationLabel = profile?.address.isNotEmpty == true
          ? profile!.address
          : profile?.community ?? '';
    }
    if (latitude == null || longitude == null) {
      throw 'Configura una ubicación válida antes de registrar este aporte.';
    }

    final status = source == PublicationModel.sourceDonor
        ? PublicationModel.statusPending
        : PublicationModel.statusAvailable;
    final document = <String, dynamic>{
      'kind': PublicationModel.kindPrepaidSupplies,
      'source': source,
      'authorUid': author.id,
      'authorName': author.name,
      'merchantUid': merchantUid,
      'merchantName': merchantName.trim(),
      'title': title.trim(),
      'products': products.trim(),
      'quantityInitial': quantity,
      'quantityAvailable': quantity,
      'description': description.trim(),
      'status': status,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
      // El historial se protege contra escrituras del cliente. Su versión
      // append-only debe ser generada por una función confiable de servidor.
      'history': <Map<String, dynamic>>[],
      'locationLabel': locationLabel.trim(),
      'latitude': latitude,
      'longitude': longitude,
    };
    if (secureUrl != null && secureUrl.isNotEmpty) {
      document['secureUrl'] = secureUrl;
    }
    if (publicId != null && publicId.isNotEmpty) {
      document['publicId'] = publicId;
    }

    try {
      final reference = await _collection.add(document);
      return reference.id;
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') {
        throw 'Firestore rechazó el registro de este aporte.';
      }
      throw 'No se pudo guardar el aporte en Firestore.';
    }
  }

  Future<String> createDiscount({
    required UserModel merchant,
    required String title,
    required String products,
    required int quantity,
    required String description,
    required double originalPrice,
    required double discountPrice,
    String? secureUrl,
    String? publicId,
    double? latitude,
    double? longitude,
    String locationLabel = '',
  }) async {
    if (!merchant.isMerchant || merchant.status != UserModel.statusActive) {
      throw 'Solo un comerciante activo puede publicar descuentos.';
    }
    if (originalPrice <= 0 ||
        discountPrice <= 0 ||
        discountPrice >= originalPrice) {
      throw 'El precio con descuento debe ser menor que el precio original.';
    }
    final discountPercent = (1 - discountPrice / originalPrice) * 100;
    final profile = await getMerchantProfile(merchant.id);
    latitude = profile?.latitude;
    longitude = profile?.longitude;
    locationLabel = profile?.address.isNotEmpty == true
        ? profile!.address
        : profile?.community ?? '';
    if (latitude == null || longitude == null) {
      throw 'Configura la ubicación de tu establecimiento antes de publicar.';
    }
    return _createPublication(
      author: merchant,
      merchantUid: merchant.id,
      merchantName: merchant.name,
      kind: PublicationModel.kindDiscount,
      source: PublicationModel.sourceMerchant,
      status: PublicationModel.statusAvailable,
      title: title,
      products: products,
      quantity: quantity,
      description: description,
      originalPrice: originalPrice,
      discountPrice: discountPrice,
      discountPercent: discountPercent,
      secureUrl: secureUrl,
      publicId: publicId,
      latitude: latitude,
      longitude: longitude,
      locationLabel: locationLabel,
    );
  }

  Future<String> createDirectDonation({
    required UserModel donor,
    required String title,
    required String products,
    required int quantity,
    required String description,
    required double latitude,
    required double longitude,
    required String locationLabel,
    String? secureUrl,
    String? publicId,
  }) async {
    if (!donor.isDonor || donor.status != UserModel.statusActive) {
      throw 'Solo un donante activo puede publicar donaciones.';
    }
    if (locationLabel.trim().isEmpty) {
      throw 'Indica una referencia para el punto de entrega.';
    }
    return _createPublication(
      author: donor,
      merchantUid: '',
      merchantName: '',
      kind: PublicationModel.kindDirectDonation,
      source: PublicationModel.sourceDonor,
      status: PublicationModel.statusAvailable,
      title: title,
      products: products,
      quantity: quantity,
      description: description,
      secureUrl: secureUrl,
      publicId: publicId,
      latitude: latitude,
      longitude: longitude,
      locationLabel: locationLabel,
    );
  }

  Future<String> _createPublication({
    required UserModel author,
    required String merchantUid,
    required String merchantName,
    required String kind,
    required String source,
    required String status,
    required String title,
    required String products,
    required int quantity,
    required String description,
    String? secureUrl,
    String? publicId,
    double? originalPrice,
    double? discountPrice,
    double? discountPercent,
    double? latitude,
    double? longitude,
    String locationLabel = '',
  }) async {
    if (title.trim().isEmpty ||
        products.trim().isEmpty ||
        description.trim().isEmpty ||
        quantity <= 0) {
      throw 'Completa todos los datos de la publicación.';
    }
    final document = <String, dynamic>{
      'kind': kind,
      'source': source,
      'authorUid': author.id,
      'authorName': author.name,
      'merchantUid': merchantUid,
      'merchantName': merchantName,
      'title': title.trim(),
      'products': products.trim(),
      'quantityInitial': quantity,
      'quantityAvailable': quantity,
      'description': description.trim(),
      'status': status,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
      'history': <Map<String, dynamic>>[],
      'locationLabel': locationLabel.trim(),
      'latitude': latitude,
      'longitude': longitude,
    };
    if (secureUrl != null && secureUrl.isNotEmpty)
      document['secureUrl'] = secureUrl;
    if (publicId != null && publicId.isNotEmpty)
      document['publicId'] = publicId;
    if (originalPrice != null) document['originalPrice'] = originalPrice;
    if (discountPrice != null) document['discountPrice'] = discountPrice;
    if (discountPercent != null) document['discountPercent'] = discountPercent;
    try {
      return (await _collection.add(document)).id;
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') {
        throw 'Firestore rechazó la publicación.';
      }
      throw 'No se pudo guardar la publicación.';
    }
  }

  Stream<List<PublicationModel>> watchAvailablePrepaid() {
    return _collection
        .where('kind', isEqualTo: PublicationModel.kindPrepaidSupplies)
        .where('status', isEqualTo: PublicationModel.statusAvailable)
        .snapshots()
        .map(_mapSnapshot)
        .map((items) {
          items.sort(
            (a, b) => (b.updatedAt ?? DateTime(0)).compareTo(
              a.updatedAt ?? DateTime(0),
            ),
          );
          return items;
        });
  }

  Future<PublicationPage> getAvailableCommunityPage({
    DocumentSnapshot<Map<String, dynamic>>? startAfter,
    int pageSize = 12,
    String? kind,
    bool newestFirst = true,
  }) async {
    // La consulta del muro no ordena en Firestore. Algunos documentos
    // históricos no tienen `updatedAt` y ordenar por ese campo puede excluirlos
    // o exigir un índice compuesto que no existe en todos los entornos. La
    // paginación se mantiene estable con el orden natural de Firestore y la
    // presentación se ordena después de convertir los documentos.
    Query<Map<String, dynamic>> query = _collection.where(
      'status',
      isEqualTo: PublicationModel.statusAvailable,
    );
    // El filtro de tipo se aplica en el cliente para evitar una consulta
    // compuesta `status + kind` que exigiría otro índice. El muro conserva la
    // paginación por `status` y puede seguir buscando dentro de todas las
    // publicaciones disponibles.
    query = query.limit(pageSize);
    if (startAfter != null) query = query.startAfterDocument(startAfter);
    final snapshot = await query.get();
    final items = _mapSnapshot(snapshot);
    items.sort((a, b) {
      final aDate = a.updatedAt ?? a.createdAt;
      final bDate = b.updatedAt ?? b.createdAt;
      if (aDate == null && bDate == null) return a.id.compareTo(b.id);
      if (aDate == null) return 1;
      if (bDate == null) return -1;
      final comparison = bDate.compareTo(aDate);
      return newestFirst ? comparison : -comparison;
    });
    return PublicationPage(
      items: items,
      lastDocument: snapshot.docs.isEmpty ? null : snapshot.docs.last,
      hasMore: snapshot.docs.length == pageSize,
    );
  }

  @Deprecated('Use getAvailableCommunityPage for the paginated feed.')
  Stream<List<PublicationModel>> watchAvailableCommunity() {
    return _collection
        .where('status', isEqualTo: PublicationModel.statusAvailable)
        .snapshots()
        .map(_mapSnapshot);
  }

  Stream<List<PublicationModel>> watchOwnPublications(String authorUid) {
    return _collection
        .where('authorUid', isEqualTo: authorUid)
        .snapshots()
        .map(_mapSnapshot);
  }

  Stream<List<PublicationModel>> watchPendingForMerchant(String merchantUid) {
    return _collection
        .where('kind', isEqualTo: PublicationModel.kindPrepaidSupplies)
        .where('merchantUid', isEqualTo: merchantUid)
        .where('status', isEqualTo: PublicationModel.statusPending)
        .snapshots()
        .map(_mapSnapshot);
  }

  Stream<List<PublicationModel>> watchMerchantContributions(
    String merchantUid,
  ) {
    return _collection
        .where('kind', isEqualTo: PublicationModel.kindPrepaidSupplies)
        .where('merchantUid', isEqualTo: merchantUid)
        .snapshots()
        .map(_mapSnapshot);
  }

  Stream<List<PublicationModel>> watchDonorContributions(String donorUid) {
    return _collection
        .where('kind', isEqualTo: PublicationModel.kindPrepaidSupplies)
        .where('authorUid', isEqualTo: donorUid)
        .snapshots()
        .map(_mapSnapshot);
  }

  Future<void> confirmContribution({
    required PublicationModel contribution,
    required UserModel merchant,
  }) async {
    await _changePendingStatus(
      contribution: contribution,
      merchant: merchant,
      status: PublicationModel.statusAvailable,
    );
  }

  Future<void> cancelPendingContribution({
    required PublicationModel contribution,
    required UserModel actor,
  }) async {
    final isOwner = actor.isDonor && contribution.authorUid == actor.id;
    final isLinkedMerchant =
        actor.isMerchant && contribution.merchantUid == actor.id;
    if (!actor.hasRole ||
        actor.status != UserModel.statusActive ||
        (!isOwner && !isLinkedMerchant) ||
        contribution.status != PublicationModel.statusPending) {
      throw 'Solo se pueden eliminar aportes pendientes autorizados.';
    }
    await _updateStatus(
      contribution: contribution,
      status: PublicationModel.statusCancelled,
      changedByUid: actor.id,
    );
  }

  Future<void> markExhausted({
    required PublicationModel contribution,
    required UserModel merchant,
  }) async {
    if (!merchant.isMerchant ||
        merchant.status != UserModel.statusActive ||
        contribution.merchantUid != merchant.id ||
        contribution.status != PublicationModel.statusAvailable) {
      throw 'No puedes cambiar el estado de este aporte.';
    }
    await _updateStatus(
      contribution: contribution,
      status: PublicationModel.statusExhausted,
      changedByUid: merchant.id,
    );
  }

  Future<void> markDirectDonationExhausted({
    required PublicationModel publication,
    required UserModel donor,
  }) async {
    if (!donor.isDonor ||
        donor.status != UserModel.statusActive ||
        publication.authorUid != donor.id ||
        publication.kind != PublicationModel.kindDirectDonation ||
        publication.status != PublicationModel.statusAvailable) {
      throw 'No puedes cambiar el estado de esta donación.';
    }
    await _updateStatus(
      contribution: publication,
      status: PublicationModel.statusExhausted,
      changedByUid: donor.id,
    );
  }

  Future<void> reportProblem({
    required PublicationModel contribution,
    required UserModel reporter,
    required String message,
  }) async {
    if (!reporter.isDonor || reporter.status != UserModel.statusActive) {
      throw 'Solo un donante activo puede reportar este aporte.';
    }
    if (contribution.authorUid != reporter.id) {
      throw 'Solo puedes reportar tus propios aportes.';
    }
    if (message.trim().isEmpty)
      throw 'Describe el problema que deseas reportar.';
    try {
      await _collection
          .doc(contribution.id)
          .collection('problem_reports')
          .doc(reporter.id)
          .set({
            'reporterUid': reporter.id,
            'reporterName': reporter.name,
            'message': message.trim(),
            'status': 'open',
            'createdAt': FieldValue.serverTimestamp(),
          });
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') {
        throw 'Firestore rechazó el reporte del problema.';
      }
      throw 'No se pudo guardar el reporte.';
    }
  }

  Future<void> _changePendingStatus({
    required PublicationModel contribution,
    required UserModel merchant,
    required String status,
  }) async {
    if (!merchant.isMerchant ||
        merchant.status != UserModel.statusActive ||
        contribution.merchantUid != merchant.id ||
        contribution.status != PublicationModel.statusPending) {
      throw 'Este aporte ya no está pendiente o no pertenece a tu comercio.';
    }
    await _updateStatus(
      contribution: contribution,
      status: status,
      changedByUid: merchant.id,
    );
  }

  Future<void> _updateStatus({
    required PublicationModel contribution,
    required String status,
    required String changedByUid,
  }) async {
    final updates = <String, dynamic>{
      'status': status,
      'updatedAt': FieldValue.serverTimestamp(),
    };
    if (status == PublicationModel.statusAvailable) {
      updates['confirmedAt'] = FieldValue.serverTimestamp();
      updates['confirmedByUid'] = changedByUid;
    }
    if (status == PublicationModel.statusCancelled) {
      updates['cancelledAt'] = FieldValue.serverTimestamp();
      updates['cancelledByUid'] = changedByUid;
    }
    if (status == PublicationModel.statusExhausted) {
      updates['quantityAvailable'] = 0;
      updates['exhaustedAt'] = FieldValue.serverTimestamp();
    }

    try {
      await _collection.doc(contribution.id).update(updates);
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') {
        throw 'Firestore rechazó el cambio de estado.';
      }
      throw 'No se pudo actualizar el estado del aporte.';
    }
  }

  List<PublicationModel> _mapSnapshot(
    QuerySnapshot<Map<String, dynamic>> snapshot,
  ) => snapshot.docs.map(PublicationModel.fromFirestore).toList();
}

class PublicationPage {
  final List<PublicationModel> items;
  final DocumentSnapshot<Map<String, dynamic>>? lastDocument;
  final bool hasMore;

  const PublicationPage({
    required this.items,
    required this.lastDocument,
    required this.hasMore,
  });
}
