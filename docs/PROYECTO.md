# YANAPAY – Documento base del proyecto

Fuente: documento de titulación (Capítulos I a III). Regla principal: si algo no está en este archivo, NO está en el alcance y no se programa.

## Estado actual
- Implementado y funcionando: nada todavía.
- Existe solo un prototipo visual en Stitch, que se va a rehacer.

## 1. Qué es
App móvil Android llamada YANAPAY ("ayudar" en quechua). Sirve para comunicar promociones de alimentos, donaciones y víveres prepagados en la comunidad de Sisid, cantón El Tambo, provincia de Cañar.

Objetivo general: desarrollar una aplicación móvil mediante herramientas digitales para la gestión de donaciones caritativas y promociones de alimentos en la comunidad de Sisid del cantón El Tambo – Cañar, 2026.

## 2. Plataforma y tecnologías (Tabla 1 del documento)
- Lenguaje y framework: Dart y Flutter. Solo Android. Se entrega como archivo APK (no se publica en Play Store).
- Firebase: Authentication, Cloud Firestore (base de datos centralizada), Cloud Storage (imágenes) y Cloud Messaging (notificaciones).
- Google Maps API para ubicar locales y puntos de entrega.
- IDE: Android Studio, Visual Studio Code y Google Antigravity. Control de versiones: Git y GitHub.
- El documento dice que el diseño se hizo en Figma; el prototipo actual está en Stitch (corregir la Tabla 1 si se mantiene Stitch).

## 3. Perfiles de usuario
Todos usan la misma app; las opciones cambian según el perfil elegido al registrarse.
- **Comerciante:** dueño de un local. Publica y actualiza promociones y registra víveres prepagados. Mantiene actualizada la cantidad disponible.
- **Ciudadano solidario (donante):** publica donaciones directas (disponibles ahora o en una fecha y hora de entrega). Las puede actualizar o retirar.
- **Persona interesada (beneficiario):** consulta promociones, donaciones y víveres prepagados, y recibe notificaciones.

## 4. Módulos
1. Usuarios y autenticación: registro, inicio de sesión y permisos según el perfil. Cada usuario solo modifica sus propias publicaciones.
2. Promociones y descuentos: nombre del producto, descripción, precio de oferta y establecimiento. Se retira cuando termina la oferta o se agota.
3. Donaciones y víveres prepagados:
   - Donación: descripción, disponibilidad, lugar de entrega, hora y fecha.
   - Víveres prepagados: la persona solidaria paga presencialmente en el local y el comerciante registra en la app los alimentos pagados, la cantidad y el lugar de retiro. Tras cada retiro actualiza la cantidad. Cuando no queda nada, deja de mostrarse. La app no procesa pagos.
4. Visualización y mapa: diferencia ofertas, donaciones directas y víveres prepagados. Filtro por tipo de apoyo. Cada publicación tiene su ubicación (local o punto de entrega) visible en un mapa.
5. Notificaciones: avisan a los usuarios interesados de nuevas publicaciones. Requieren internet y notificaciones habilitadas. Al abrirlas se ve el anuncio.
Además: validaciones básicas (por ejemplo, que la publicación tenga descripción y lugar).

## 5. Requerimientos funcionales
| Código | Qué hace | Actor | Datos obligatorios | Reglas y excepciones |
|---|---|---|---|---|
| RF_01 | Registrarse | Todos | Nombre, correo, contraseña, tipo de perfil | Si el correo ya existe o falta un dato, no avanza y avisa |
| RF_02 | Iniciar sesión | Todos | Correo y contraseña | Datos incorrectos: mensaje de error. Entra a la pantalla principal según su perfil |
| RF_03 | Consultar donaciones | Persona interesada | Ninguno | Solo muestra donaciones con cantidad mayor a cero. Sin internet no carga. Sin donaciones: mensaje "no hay apoyos por el momento" |
| RF_04 | Consultar promociones | Persona interesada | Ninguno | No muestra promociones con cantidad cero. Sin ofertas: mensaje "no hay ofertas vigentes" |
| RF_05 | Publicar donaciones | Ciudadano solidario | Descripción, cantidad disponible, lugar de entrega, hora y fecha | Sin descripción o lugar no guarda. El donante marca la publicación como finalizada cuando entrega |
| RF_06 | Publicar promociones y víveres prepagados | Comerciante | Nombre del producto, precio de oferta (si es promoción), lugar del local, cantidad | Letras en cantidad o precio: error. El comerciante resta la cantidad conforme se vende o retira; al llegar a cero pasa a "agotado" |
| RF_07 | Visualizar por ubicación y tipo de apoyo | Todos | Permiso de ubicación del celular | Sin permiso: igual muestra los locales de la comunidad. Tocar un punto muestra qué hay ahí |

## 6. Requerimientos no funcionales
- RNF_01 Usabilidad: colores claros, botones legibles; registrarse o publicar sin manual.
- RNF_02 Seguridad: contraseñas cifradas en Firebase; no se ven datos de otras cuentas.
- RNF_03 Integridad: las publicaciones no se borran solas.
- RNF_04 Disponibilidad: consultas siempre que haya internet; sin internet muestra aviso de falta de conexión.
- RNF_05 Compatibilidad: instalable y abrible en Android sin fallos.
- RNF_06 Mantenibilidad: código Flutter ordenado para poder agregar otras comunidades.
- RNF_07 Rendimiento: listas y mapa cargan en máximo 3 a 5 segundos con datos móviles 3G o 4G estables.

## 7. Fuera de alcance (no programar)
- Pasarela de pagos o transferencias de dinero.
- iOS, web o escritorio. Publicación en Play Store.
- Entrega a domicilio (el retiro es presencial).
- Comentarios o mensajes entre usuarios.
- Reservas de alimentos.
- Perfil de administrador.
- Verificar identidad de usuarios, veracidad de la información, situación económica, condición de necesidad o estado de conservación de los alimentos.
- Códigos QR, calificaciones, favoritos.
- Otras comunidades distintas de Sisid.

## 8. Vocabulario obligatorio
Usar: promociones, donaciones, víveres prepagados, comerciante, ciudadano solidario, persona interesada.
No usar (no están en el documento): aporte, canasta, comisión, red, calificación.

## 9. Puntos del documento por resolver
1. Reservas: la Justificación habla de "reservarlos", pero el Alcance las excluye. Se sigue el Alcance (sin reservas) y hay que corregir la Justificación.
2. Quién ve las listas: RF_03 y RF_04 son solo de la persona interesada, pero la sección 3.1 dice que el donante también consulta donaciones y promociones. Falta decidir.
3. Notificaciones automáticas: enviarlas al publicar algo necesita un servidor (por ejemplo, Cloud Functions). El documento no lo menciona.
4. Plan de Firebase: el documento dice plan gratuito Spark, pero Cloud Storage puede exigir plan Blaze. Verificar en la consola.
5. Google Maps puede exigir facturación activada. Verificar.
6. RF_07 pone el permiso de ubicación como "obligatorio", pero en excepciones dice que sin permiso igual funciona. Se trata como opcional.

## 10. Reglas para el agente
- No agregar funciones que no estén en este archivo.
- No marcar nada como terminado hasta que se haya probado en el celular.
- Avanzar un módulo a la vez; no tocar lo que ya funciona sin motivo.
- Explicar qué se va a hacer antes de hacerlo; comentar el código en español.
- Preguntar antes de asumir cuando algo no esté definido aquí.
