# Proyecto YANAPAY

Aplicación móvil Android hecha con Flutter y Dart para un proyecto de titulación (TESA). Gestiona promociones de alimentos, donaciones y víveres prepagados en la comunidad de Sisid, cantón El Tambo, Cañar, Ecuador.

## Tecnologías (no cambiar sin preguntar)
- Flutter y Dart, solo Android.
- Firebase: Authentication, Cloud Firestore, Cloud Storage y Cloud Messaging.
- Google Maps para ubicar locales y puntos de entrega.
- ID de la app: ec.edu.tesa.yanapay

## Perfiles de usuario
1. Comerciante: publica promociones y registra víveres prepagados.
2. Ciudadano solidario (donante): publica donaciones.
3. Persona interesada: consulta promociones y donaciones.
Todos usan la misma app, con opciones según su perfil.
Registro con nombre, correo, contraseña y tipo de perfil.

## Funciones previstas
Registro, inicio de sesión, consulta de donaciones, consulta de promociones, publicar donaciones, publicar promociones y víveres prepagados, mapa con filtro por tipo de apoyo, notificaciones.
Prioridad visual: las promociones van primero; donaciones y víveres prepagados son complemento.

## Lo que NO se debe hacer
- No agregar pagos ni transferencias.
- No crear perfil de administrador, chat, comentarios ni reservas.
- No hacer versiones para iOS, web o escritorio.
- No verificar identidad ni situación económica de los usuarios.
- No agregar funciones que no estén en esta lista.

## Forma de trabajar
- Trabajar un módulo a la vez y esperar mi confirmación antes de seguir.
- Antes de escribir código, explicar en español sencillo qué se va a hacer y qué archivos se tocan.
- No modificar código que ya funciona sin explicar la razón.
- No agregar paquetes nuevos sin preguntarme primero.
- Comentarios en español, breves y claros.
- Después de cada cambio, ejecutar flutter analyze y avisar si hay errores.
- Diseño propio, no una app genérica. Paleta "Tierra y Maíz".