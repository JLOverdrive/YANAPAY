# YANAPAY – Sistema de diseño y mapa de pantallas

Estado: PROPUESTA. Todavía no está implementado ni aprobado por completo.
El contenido y las funciones salen de PROYECTO.md. Este archivo solo define cómo se ve.

## 1. Identidad
Cercana, cálida y comunitaria. Que se sienta como un anuncio de la comunidad y no como una app de delivery. Sin estrellas, sin favoritos, sin cifras inventadas.

## 2. Paleta (dirección A: tierra y maíz)
| Uso | Color | Hex |
|---|---|---|
| Fondo | Crema | #FAF3E6 |
| Superficie (tarjetas) | Crema claro | #FFFBF3 |
| Borde | Arena | #E6DAC3 |
| Principal | Verde profundo | #1F4D3A |
| Acento promociones | Terracota | #B34A25 |
| Acento víveres prepagados | Maíz | #E8B33C |
| Texto | Café oscuro | #2B2118 |
| Texto secundario | Café suave | #6B5E50 |
| Agotado o finalizado | Gris cálido | #8A8175 |
| Error | Rojo | #B3261E |

Tipo de apoyo = color fijo en toda la app (lista, mapa y detalle):
- Promoción: terracota.
- Donación directa: verde.
- Víveres prepagados: maíz (con texto oscuro encima).

Contraste calculado de forma aproximada: texto verde sobre crema, cerca de 9:1; blanco sobre terracota #B34A25, cerca de 5:1; texto verde sobre maíz, cerca de 5:1. Comprobar de nuevo con una herramienta de contraste antes de cerrar el diseño.

## 3. Tipografía (propuesta, de Google Fonts)
- Títulos: Fraunces (con carácter, no es la típica).
- Texto y botones: Nunito Sans.
- Mínimo 16 px en texto de lectura y botones grandes (mucha gente usará la app con poca práctica).

## 4. Forma y componentes
- Esquinas redondeadas moderadas (12 a 16 px), no formas de burbuja.
- Tarjetas planas con borde arena, sin sombras fuertes.
- Un motivo geométrico escalonado inspirado en tejidos andinos, usado poco (cabeceras y estados vacíos). Conviene que alguien de la comunidad lo revise.
- Foto opcional en cada publicación. Diseñar pensando en fotos tomadas con celular, no profesionales; sin foto, mostrar un ícono del tipo de apoyo.
- Estados siempre visibles con etiqueta: Vigente, Agotado, Finalizado.
- Textos amigables y claros en los mensajes vacíos y de error.

## 5. Mapa de pantallas
### Comunes
- P01 Splash.
- P02 Registro (RF_01): nombre, correo, contraseña y elección de perfil.
- P03 Inicio de sesión (RF_02).
- P04 Mapa (RF_07): puntos por tipo, filtro por tipo de apoyo, tocar un punto abre un resumen.
- P05 Detalle de publicación: promoción, donación o víveres prepagados, con ubicación.
- P06 Perfil: datos de la cuenta y cerrar sesión.

### Persona interesada
- P07 Inicio: listas con filtro Todos, Promociones, Donaciones y Víveres prepagados (RF_03 y RF_04).
- P08 Notificaciones: lista; al abrir una se va al detalle (P05).

### Ciudadano solidario
- P09 Mis donaciones: lista con estado Vigente o Finalizado.
- P10 Crear o editar donación (RF_05): descripción, cantidad, lugar de entrega, hora y fecha, foto.
- Acción: marcar como finalizada.

### Comerciante
- P11 Mis publicaciones: promociones y víveres prepagados con estado Vigente o Agotado.
- P12 Crear o editar promoción (RF_06): producto, descripción, precio de oferta, local, cantidad, foto.
- P13 Registrar víveres prepagados (RF_06): alimentos pagados, cantidad, lugar de retiro.
- Diálogo: actualizar cantidad (tras cada retiro).

### Compartidas por creación
- P14 Elegir ubicación en el mapa (local o punto de entrega), usada en P10, P12 y P13.
- Diálogo: confirmar retirar una publicación.

### Estados especiales
- P15 Sin internet (RNF_04).
- P16 Sin publicaciones: "no hay apoyos por el momento" u "no hay ofertas vigentes".
- P17 Permiso de ubicación denegado: el mapa sigue mostrando los locales.

## 6. Navegación inferior por perfil
- Persona interesada: Inicio, Mapa, Notificaciones, Perfil.
- Ciudadano solidario: Mis donaciones, Mapa, Perfil.
- Comerciante: Mis publicaciones, Mapa, Perfil.
Pendiente: decidir si donante y comerciante también ven la pantalla de Inicio (punto 2 de PROYECTO.md, sección 9).
