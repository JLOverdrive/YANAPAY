# YANAPAY

YANAPAY es una aplicación móvil comunitaria para facilitar la conexión entre personas, comerciantes y ciudadanos solidarios alrededor del acceso y la entrega de alimentos.

## Objetivo

Centralizar publicaciones de alimentos, aportes de víveres prepagados, ubicaciones de comercios y notificaciones internas de seguimiento en una aplicación Android.

## Tecnologías utilizadas

- Flutter y Dart.
- Firebase Core, Firebase Authentication y Cloud Firestore.
- Google Sign-In.
- Flutter Map, OpenStreetMap y geolocalización.
- Cloudinary mediante una firma solicitada al backend.
- Firebase Cloud Functions para generar notificaciones internas de los aportes prepagados.
- Pruebas con Flutter Test, Node.js y Firebase Emulator Suite.

## Funcionalidades implementadas

- Pantalla de bienvenida, registro e inicio de sesión con correo o Google.
- Selección de perfil: comerciante, ciudadano solidario o persona interesada.
- Gestión y consulta de publicaciones de alimentos.
- Mapa comunitario con publicaciones y comercios.
- Aportes de víveres prepagados y confirmación por parte del comerciante.
- Notificaciones internas de solicitudes pendientes y confirmaciones, almacenadas en Firestore y generadas mediante Cloud Functions.
- No se implementan notificaciones push mediante Firebase Cloud Messaging.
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

## Descarga del APK

- **Versión oficial:** v1.0.0 (Build 1.0.0+1)
- **Descarga directa del APK:** [YANAPAY_v1.0.0.apk](https://github.com/JLOverdrive/YANAPAY/releases/download/v1.0.0/YANAPAY_v1.0.0.apk)
- **Publicación en GitHub Releases:** [YANAPAY v1.0.0](https://github.com/JLOverdrive/YANAPAY/releases/tag/v1.0.0)
- **Identificador de integridad (SHA-256):** `3CE0F16841ADE344BC8BBD60CFCF456238BCE6B36390B9AEA711F98F8B4872C6`
- **Etiqueta Git asociada:** [`v1.0.0`](https://github.com/JLOverdrive/YANAPAY/tree/v1.0.0) (asociada al commit de compilación `9c449f648950bd11951ad8a30f41b61db4212fd2`)
