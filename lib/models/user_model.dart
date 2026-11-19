import 'package:cloud_firestore/cloud_firestore.dart';

/// Modelo de datos que representa a un usuario en el proyecto YANAPAY.
/// Almacena información esencial según RF_01 y RNF_02 de PROYECTO.md.
class UserModel {
  final String id;
  final String name;
  final String email;
  final String role;
  final DateTime? createdAt;

  // Constantes de perfiles oficiales según la sección 3 de PROYECTO.md
  static const String roleMerchant = 'comerciante';
  static const String roleDonor = 'ciudadano_solidario';
  static const String roleBeneficiary = 'persona_interesada';

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.createdAt,
  });

  /// Nombre amigable del perfil en español para mostrar en la interfaz.
  String get roleDisplayName {
    switch (role) {
      case roleMerchant:
        return 'Comerciante';
      case roleDonor:
        return 'Ciudadano solidario';
      case roleBeneficiary:
        return 'Persona interesada';
      default:
        return 'Usuario';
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
      role: data['role'] as String? ?? roleBeneficiary,
      createdAt: created,
    );
  }

  /// Convierte los datos a un mapa para guardarlo en Cloud Firestore.
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'role': role,
      'createdAt': createdAt != null
          ? Timestamp.fromDate(createdAt!)
          : FieldValue.serverTimestamp(),
    };
  }
}
