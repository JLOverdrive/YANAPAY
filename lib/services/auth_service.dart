import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_model.dart';

/// Servicio encargado de la autenticación y la gestión de usuarios.
/// Interactúa con Firebase Authentication y Cloud Firestore.
class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Obtiene el usuario autenticado actualmente en Firebase Auth.
  User? get currentUser => _auth.currentUser;

  /// Stream que notifica cambios en el estado de autenticación.
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Registra un nuevo usuario con correo, contraseña, nombre y rol (RF_01).
  /// Si falla el guardado en Firestore, elimina la cuenta para evitar inconsistencias.
  Future<UserModel> register({
    required String name,
    required String email,
    required String password,
    required String role,
  }) async {
    UserCredential? credential;
    try {
      credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final String uid = credential.user!.uid;
      final userModel = UserModel(
        id: uid,
        name: name.trim(),
        email: email.trim(),
        role: role,
        createdAt: DateTime.now(),
      );

      // Guardar el perfil en Cloud Firestore
      await _firestore
          .collection('users')
          .doc(uid)
          .set(userModel.toMap());

      return userModel;
    } on FirebaseAuthException catch (e) {
      throw _translateAuthError(e);
    } catch (e) {
      // Si la cuenta se creó en Auth pero falló Firestore, eliminarla inmediatamente
      if (credential?.user != null) {
        try {
          await credential!.user!.delete();
        } catch (_) {
          // Fallback silencioso si no se pudo eliminar
        }
      }
      throw 'No se pudo guardar la información de la cuenta. Inténtalo de nuevo.';
    }
  }

  /// Inicia sesión con correo y contraseña (RF_02).
  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final String uid = credential.user!.uid;
      final userModel = await getUserProfile(uid);

      if (userModel == null) {
        throw 'No se encontró la información del perfil del usuario.';
      }

      return userModel;
    } on FirebaseAuthException catch (e) {
      throw _translateAuthError(e);
    } catch (e) {
      if (e is String) rethrow;
      throw 'Ocurrió un error al iniciar sesión. Inténtalo de nuevo.';
    }
  }

  /// Consulta el documento del usuario en Cloud Firestore según su UID.
  Future<UserModel?> getUserProfile(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      if (!doc.exists) {
        return null;
      }
      return UserModel.fromFirestore(doc);
    } catch (e) {
      throw 'Error al consultar datos de usuario. Verifica tu conexión.';
    }
  }

  /// Cierra la sesión activa en Firebase Auth.
  Future<void> logout() async {
    await _auth.signOut();
  }

  /// Traduce los códigos de error de Firebase a mensajes en español sencillo.
  String _translateAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Correo o contraseña incorrectos.';
      case 'email-already-in-use':
        return 'Este correo ya tiene una cuenta registrada.';
      case 'weak-password':
        return 'La contraseña debe tener al menos 6 caracteres.';
      case 'invalid-email':
        return 'El formato del correo electrónico no es válido.';
      case 'network-request-failed':
        return 'Sin conexión. Conéctate a internet para continuar.';
      case 'too-many-requests':
        return 'Muchos intentos fallidos. Por favor, espera un momento.';
      default:
        return 'Error de autenticación (${e.code}). Inténtalo de nuevo.';
    }
  }
}
