import 'package:cloud_firestore/cloud_firestore.dart';

/// Modelo de datos que representa a un usuario en el proyecto YANAPAY.
/// Almacena información esencial según RF_01 y RNF_02 de PROYECTO.md.
class UserModel {
  final String id;
  final String name;
  final String email;
  final String? role;
  final String status;
  final DateTime? createdAt;

  // Constantes de perfiles oficiales según la sección 3 de PROYECTO.md
  static const String roleMerchant = 'comerciante';
  static const String roleDonor = 'ciudadano_solidario';
  static const String roleDonorCanonical = 'donante';
  static const String roleBeneficiary = 'persona_interesada';
  static const String roleBeneficiaryCanonical = 'beneficiario';
  static const String statusActive = 'active';
  static const String statusPendingRole = 'pending_role';

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.role,
    this.status = statusActive,
    this.createdAt,
  });

  bool get hasRole => role != null && role!.isNotEmpty;

  bool get isMerchant => role == roleMerchant;

  bool get isDonor => role == roleDonor || role == roleDonorCanonical;

  bool get isBeneficiary =>
      role == roleBeneficiary || role == roleBeneficiaryCanonical;

  /// Nombre amigable del perfil en español para mostrar en la interfaz.
  String get roleDisplayName {
    switch (role) {
      case roleMerchant:
        return 'Comerciante';
      case roleDonor:
      case roleDonorCanonical:
        return 'Ciudadano solidario';
      case roleBeneficiary:
      case roleBeneficiaryCanonical:
        return 'Persona interesada';
      default:
        return 'Perfil pendiente';
    }
  }

  /// Crea una instancia a partir de un documento de Cloud Firestore.
  factory UserModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> snapshot,
  ) {
    final data = snapshot.data() ?? {};
    DateTime? created;
    if (data['createdAt'] is Timestamp) {
      created = (data['createdAt'] as Timestamp).toDate();
    }

    return UserModel(
      id: snapshot.id,
      name: data['name'] as String? ?? '',
      email: data['email'] as String? ?? '',
      role: data['role'] as String?,
      status:
          data['status'] as String? ??
          ((data['role'] as String?) == null
              ? statusPendingRole
              : statusActive),
      createdAt: created,
    );
  }

  /// Convierte los datos a un mapa para guardarlo en Cloud Firestore.
  Map<String, dynamic> toMap() {
    final data = <String, dynamic>{
      'name': name,
      'email': email,
      'status': status,
      'createdAt': createdAt != null
          ? Timestamp.fromDate(createdAt!)
          : FieldValue.serverTimestamp(),
    };

    if (role != null && role!.isNotEmpty) {
      data['role'] = role;
    }

    return data;
  }
}
