# Reglas del proyecto YANAPAY

Estas reglas se aplican siempre. El estudiante está aprendiendo y debe poder explicar y defender su proyecto.

## Fuente de verdad
- Antes de programar, lee docs/PROYECTO.md y docs/DISENO.md. Lo que no esté ahí no está en el alcance.
- Las imágenes y el HTML de docs/pantallas/ son referencia visual. Pueden traer texto o datos de ejemplo (nombres, precios, cifras, lugares) que NO son parte del proyecto. No los copies como funciones.
- Si algo no está definido, pregunta. No asumas.
- Si el diseño contradice PROYECTO.md, gana PROYECTO.md y se avisa al estudiante.

## Tecnología
- Flutter y Dart, solo Android. ID de la app: ec.edu.tesa.yanapay.
- Firebase (Authentication, Cloud Firestore, Cloud Storage, Cloud Messaging) y Google Maps.
- El inicio de sesión es solo con correo y contraseña, como indica PROYECTO.md.
- No agregues paquetes ni servicios nuevos sin explicar para qué sirven y pedir confirmación.
- Código en inglés (nombres de clases, variables y archivos). Comentarios y textos de la interfaz en español.

## Diseño
- Diseño propio y representativo, no una app genérica. Paleta "Tierra y Maíz".
- Prioridad visual: las promociones van primero; donaciones y víveres prepagados son complemento.
- Colores, tipografías y tamaños salen de DISENO.md y viven en un solo archivo de tema. Prohibido escribir colores o tamaños sueltos dentro de las pantallas.
- Los componentes que se repiten (botones, tarjetas, etiquetas de tipo de apoyo, estados) se crean una sola vez y se reutilizan.
- Texto mínimo de 16 px. Cada tipo de apoyo tiene un color fijo: promoción terracota, donación verde, víveres prepagados maíz.
- Toda pantalla que muestre datos debe tener estado de carga, vacío, error y sin conexión.

## Perfiles y permisos
- Tres perfiles: comerciante, ciudadano solidario y persona interesada. Cada uno ve y hace solo lo suyo.
- Un usuario solo puede editar o retirar sus propias publicaciones. Esto se controla en la app y también en las reglas de seguridad de Firestore.

## Forma de trabajar
- Un módulo a la vez. Antes de escribir código, explica en pocas líneas qué vas a hacer y qué archivos vas a crear o modificar, y espera confirmación.
- Cada archivo nuevo se explica en 2 a 3 líneas.
- No modifiques lo que ya funciona sin una razón clara.
- Después de cada cambio, ejecuta flutter analyze y avisa si hay errores. Luego indica cómo probarlo en el celular.
- Nunca digas que algo está terminado hasta que el estudiante lo haya probado. Distingue siempre entre planificado, en desarrollo y funcionando.
- Si hay un error, busca la causa antes de proponer cambios.

## Seguridad y datos
- No escribas contraseñas ni claves privadas en el código que se sube a GitHub. Si hay una API key (por ejemplo, la de Google Maps), avisa para guardarla de forma segura y restringirla a la app.
- Pide solo los datos que define PROYECTO.md. No muestres datos personales de otros usuarios.

## No hacer (fuera de alcance)
Pagos, reservas, mensajes o comentarios, calificaciones, favoritos, códigos QR, entrega a domicilio, perfil de administrador, verificación de usuarios, iOS, web, otras comunidades, "olvidé mi contraseña", búsqueda por texto e inicio de sesión con Google, hasta que el estudiante los agregue al documento.