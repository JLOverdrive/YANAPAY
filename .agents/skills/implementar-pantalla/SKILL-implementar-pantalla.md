---
name: implementar-pantalla
description: Implementa en Flutter una pantalla de YANAPAY a partir de su diseño (P01 a P17), respetando PROYECTO.md y DISENO.md. Úsala cuando el estudiante pida programar, crear o corregir una pantalla o su lógica.
---

## Objetivo
Convertir una pantalla diseñada en una pantalla Flutter que funcione, sin agregar nada fuera del alcance y explicando cada paso al estudiante.

## Instrucciones
1. Identifica la pantalla (P##) en la sección 5 de docs/DISENO.md y su requerimiento (RF_##) en docs/PROYECTO.md.
2. Mira la imagen docs/pantallas/P##.png y, si existe, su HTML en docs/pantallas/. Úsalos solo como referencia visual.
3. Haz una lista corta de lo que SÍ lleva la pantalla según PROYECTO.md y de lo que la imagen trae de ejemplo y NO se programa (cifras, nombres, estrellas, distancias, insignias de verificado, etc.). Muéstrasela al estudiante.
4. Revisa si ya existen el tema y los componentes reutilizables. Reutilízalos y crea solo los que falten.
5. Explica el plan (archivos a crear o modificar) y espera confirmación.
6. Programa la pantalla usando solo los colores, tipografías y tamaños del tema.
7. Implementa las validaciones y los mensajes de error del RF correspondiente, y los estados: cargando, vacío, error y sin conexión.
8. Si la pantalla lee o escribe datos, usa solo los campos definidos en PROYECTO.md.
9. Indica cómo probarla en el celular y qué debe ver el estudiante si funciona.
10. Resume qué funciona, qué falta y qué depende de otras pantallas. No la des por terminada hasta que el estudiante la pruebe.

## Restricciones
- No inventes funciones, textos ni datos que no estén en el documento.
- No cambies pantallas que ya funcionan sin motivo.
- Si el diseño contradice PROYECTO.md, gana PROYECTO.md y se avisa al estudiante.
