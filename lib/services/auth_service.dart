import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../models/user_model.dart';

/// Resultado del acceso con Google.
///
/// Un usuario nuevo puede estar autenticado en Firebase pero todavía no tener
/// un perfil en Firestore porque aún no ha elegido su rol.
class GoogleAuthResult {
  final UserModel? profile;
  final bool cancelled;

  const GoogleAuthResult({this.profile, this.cancelled = false});

  const GoogleAuthResult.cancelled() : profile = null, cancelled = true;

  bool get requiresRoleSelection =>
      !cancelled && (profile == null || !profile!.hasRole);
}

/// Servicio encargado de la autenticación y la gestión de usuarios.
/// Interactúa con Firebase Authentication y Cloud Firestore.
class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn.instance;
  static Future<void>? _googleInitialization;

  /// Obtiene el usuario autenticado actualmente en Firebase Auth.
  User? get currentUser => _auth.currentUser;

  /// Stream que notifica cambios en el estado de autenticación.
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Obtiene un ID Token actualizado para llamadas autenticadas a servicios
  /// externos. El token solo se devuelve en memoria y nunca se persiste.
  Future<String> getFreshIdToken() async {
    final user = _auth.currentUser;
    if (user == null) {
      throw 'No hay una sesión autenticada.';
    }

    try {
      final token = await user.getIdToken(true);
      if (token == null || token.isEmpty) {
        throw 'Firebase no devolvió un ID Token válido.';
      }
      return token;
    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'user-token-expired':
        case 'invalid-user-token':
          throw 'Tu sesión expiró. Inicia sesión nuevamente.';
        case 'network-request-failed':
          throw 'No se pudo actualizar la sesión por un problema de conexión.';
        default:
          throw 'No se pudo validar la sesión actual.';
      }
    }
  }

  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      if (e.code == 'network-request-failed') {
        throw 'No se pudo enviar el enlace por un problema de conexión.';
      }
      throw 'No se pudo enviar el enlace de restablecimiento.';
    }
  }

  /// Registra un nuevo usuario con correo, contraseña y nombre.
  /// El rol se completa posteriormente en la pantalla 04.
  /// Si falla el guardado en Firestore, elimina la cuenta para evitar inconsistencias.
  Future<UserModel> register({
    required String name,
    required String email,
    required String password,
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
        status: UserModel.statusPendingRole,
        createdAt: DateTime.now(),
      );

      // Guardar el perfil en Cloud Firestore
      await _firestore.collection('users').doc(uid).set(userModel.toMap());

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

  /// Inicia sesión con Google y consulta el perfil asociado al UID de Firebase.
  /// Los usuarios nuevos quedan registrados como pendientes, sin asignarles rol.
  Future<GoogleAuthResult> signInWithGoogle() async {
    try {
      await (_googleInitialization ??= _googleSignIn.initialize());

      final googleAccount = await _googleSignIn.authenticate();
      final googleAuthentication = googleAccount.authentication;
      final idToken = googleAuthentication.idToken;

      if (idToken == null || idToken.isEmpty) {
        throw 'Google no devolvió un token de identificación válido.';
      }

      final credential = GoogleAuthProvider.credential(idToken: idToken);
      final userCredential = await _auth.signInWithCredential(credential);
      final firebaseUser = userCredential.user;

      if (firebaseUser == null) {
        throw 'No se pudo obtener el usuario autenticado.';
      }

      var profile = await getUserProfile(firebaseUser.uid);
      if (profile == null) {
        profile = UserModel(
          id: firebaseUser.uid,
          name: firebaseUser.displayName?.trim() ?? '',
          email: firebaseUser.email?.trim() ?? '',
          status: UserModel.statusPendingRole,
          createdAt: DateTime.now(),
        );
        await _firestore
            .collection('users')
            .doc(firebaseUser.uid)
            .set(profile.toMap(), SetOptions(merge: true));
      }
      return GoogleAuthResult(profile: profile);
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        return const GoogleAuthResult.cancelled();
      }
      throw _translateGoogleError(e);
    } on FirebaseAuthException catch (e) {
      throw _translateAuthError(e);
    } catch (e) {
      if (e is String) rethrow;
      throw 'No se pudo iniciar sesión con Google. Inténtalo de nuevo.';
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

  /// Completa el perfil pendiente del usuario autenticado.
  /// Una transacción evita sobrescribir un rol que otro proceso ya haya guardado.
  Future<UserModel> assignRole(
    String role, {
    String? establishmentName,
    String? community,
  }) async {
    const validRoles = <String>{
      UserModel.roleMerchant,
      UserModel.roleDonor,
      UserModel.roleBeneficiary,
    };
    if (!validRoles.contains(role)) {
      throw 'El perfil seleccionado no es válido.';
    }
    if (role == UserModel.roleMerchant &&
        (establishmentName == null ||
            establishmentName.trim().isEmpty ||
            community == null ||
            community.trim().isEmpty)) {
      throw 'Completa el nombre y la comunidad de tu establecimiento.';
    }

    final firebaseUser = _auth.currentUser;
    if (firebaseUser == null) {
      throw 'Tu sesión expiró. Inicia sesión nuevamente.';
    }

    final reference = _firestore.collection('users').doc(firebaseUser.uid);
    try {
      return await _firestore.runTransaction((transaction) async {
        final snapshot = await transaction.get(reference);
        if (!snapshot.exists) {
          throw 'No se encontró el perfil de tu cuenta.';
        }

        final existing = UserModel.fromFirestore(snapshot);
        if (existing.hasRole) {
          return existing;
        }

        transaction.update(reference, {
          'role': role,
          'status': UserModel.statusActive,
        });
        if (role == UserModel.roleMerchant) {
          transaction.set(
            _firestore.collection('merchant_profiles').doc(existing.id),
            {
              'merchantUid': existing.id,
              'establishmentName': establishmentName!.trim(),
              'community': community!.trim(),
              'address': '',
              'hasLocation': false,
              'isEnabled': true,
              'createdAt': FieldValue.serverTimestamp(),
              'updatedAt': FieldValue.serverTimestamp(),
            },
          );
        }
        return UserModel(
          id: existing.id,
          name: existing.name,
          email: existing.email,
          role: role,
          status: UserModel.statusActive,
          createdAt: existing.createdAt,
        );
      });
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') {
        throw 'No tienes permisos para completar tu perfil.';
      }
      throw 'No se pudo guardar tu perfil. Verifica tu conexión e inténtalo de nuevo.';
    } catch (e) {
      if (e is String) rethrow;
      throw 'No se pudo guardar tu perfil. Verifica tu conexión e inténtalo de nuevo.';
    }
  }

  /// Cierra la sesión activa en Firebase Auth.
  Future<void> logout() async {
    await _auth.signOut();
    try {
      await _googleSignIn.signOut();
    } catch (_) {
      // Firebase Auth ya quedó cerrada; Google puede no haber sido inicializado.
    }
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

  String _translateGoogleError(GoogleSignInException e) {
    switch (e.code) {
      case GoogleSignInExceptionCode.clientConfigurationError:
      case GoogleSignInExceptionCode.providerConfigurationError:
        return 'Google no está configurado para esta aplicación.';
      case GoogleSignInExceptionCode.uiUnavailable:
        return 'No se pudo abrir el selector de cuentas de Google.';
      case GoogleSignInExceptionCode.interrupted:
        return 'El acceso con Google fue interrumpido. Inténtalo de nuevo.';
      case GoogleSignInExceptionCode.userMismatch:
      case GoogleSignInExceptionCode.unknownError:
        return 'No se pudo iniciar sesión con Google. Inténtalo de nuevo.';
      case GoogleSignInExceptionCode.canceled:
        return 'El acceso con Google fue cancelado.';
    }
  }
}
