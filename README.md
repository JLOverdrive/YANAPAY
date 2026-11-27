# YANAPAY

YANAPAY es una aplicación móvil comunitaria para facilitar la conexión entre personas, comerciantes y ciudadanos solidarios alrededor del acceso y la entrega de alimentos.

## Objetivo

Centralizar publicaciones de alimentos, aportes de víveres prepagados, ubicaciones de comercios y notificaciones de seguimiento en una aplicación Android.

## Tecnologías utilizadas

- Flutter y Dart.
- Firebase Core, Firebase Authentication y Cloud Firestore.
- Google Sign-In.
- Flutter Map, OpenStreetMap y geolocalización.
- Cloudinary mediante una firma solicitada al backend.
- Firebase Cloud Functions para notificaciones.
- Pruebas con Flutter Test, Node.js y Firebase Emulator Suite.

## Funcionalidades implementadas

- Pantalla de bienvenida, registro e inicio de sesión con correo o Google.
- Selección de perfil: comerciante, ciudadano solidario o persona interesada.
- Gestión y consulta de publicaciones de alimentos.
- Mapa comunitario con publicaciones y comercios.
- Aportes de víveres prepagados y confirmación por parte del comerciante.
- Notificaciones de solicitudes pendientes y confirmaciones.
- Carga de fotografías mediante Cloudinary.
- Perfil, datos de usuario, configuración, ayuda y sección informativa de YANAPAY.

## Requisitos

- Flutter compatible con Dart 3.14.0.
- Android Studio o SDK de Android configurado.
- Un dispositivo Android o emulador.
- Configuración válida de Firebase para Android en `android/app/google-services.json` y `lib/firebase_options.dart`.
- Configuración del backend de Cloudinary/Firebase Functions según el entorno de ejecución.

## Instalación y ejecución

```powershell
flutter pub get
flutter run
```

Para ejecutar con los emuladores de Firebase en modo debug:

```powershell
flutter run --dart-define=USE_FIREBASE_EMULATORS=true
```

## Generar el APK

```powershell
flutter build apk --release
```

El APK universal se genera en `build/app/outputs/flutter-apk/app-release.apk`. La copia de entrega se denomina `YANAPAY_v1.0.0.apk` cuando la compilación final se completa.

> La configuración actual de Gradle usa la firma debug para permitir la compilación release local. Antes de distribuirla en una tienda, debe configurarse una firma release privada fuera del repositorio.

## Estructura general

- `lib/`: aplicación Flutter, pantallas, modelos, servicios y widgets.
- `android/`: configuración y recursos Android.
- `assets/`: imágenes y tipografías de la identidad visual.
- `functions/`: funciones y pruebas de Firebase Cloud Functions.
- `emulator-tests/`: pruebas de reglas de Firestore con emulador.
- `test/`: pruebas Flutter.
- `docs/`: evidencias y recursos de documentación.

## Descarga del APK

Se añadirá aquí el enlace de GitHub Releases cuando el repositorio y la versión final se publiquen.
