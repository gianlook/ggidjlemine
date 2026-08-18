# Bitácora de desarrollo — Mina Wiki Idle

Historial de avances del proyecto. Cada entrada nueva se agrega **arriba** (orden cronológico inverso, lo más reciente primero).

Formato de cada entrada:

```
## [AAAA-MM-DD] Fase X — Título de la fase/tarea
**Qué se hizo:** resumen de lo realizado.
**Archivos afectados:** lista de archivos/carpetas creados o modificados.
**Cómo verificar:** pasos concretos para comprobar que quedó bien.
**Costo:** $0 / detalle si hubo algún gasto.
**Pendientes / notas:** cosas abiertas, decisiones que faltan, riesgos a vigilar.
```

---

## [2026-08-18] Fase 1 (parte 2) — Compilación a APK: bloqueada por un bug de Godot, se propone salida interina

**Qué se hizo:**
El código del juego (Fase 1) quedó terminado y subido desde el mensaje anterior. Esta entrada documenta el trabajo posterior tratando de generar el APK de prueba automáticamente:

- Se corrigieron varios problemas **reales** en la compilación automática, que quedan resueltos de forma permanente:
  - Ruta de las plantillas de exportación de Godot en el contenedor de CI.
  - Ruta del keystore de depuración (Godot no interpreta `~`).
  - Falta de `JAVA_HOME` en el entorno.
  - La plantilla de build de Android (`android/build/`) debe estar **instalada dentro del proyecto** (paso equivalente a "Project > Install Android Build Template" del editor) — es imprescindible para el build con Gradle.
  - Un error de sintaxis YAML propio (heredoc mal indentado) que impedía que el flujo corriera.
  - El `export_presets.cfg` no tenía configurado el keystore de depuración (Godot 4.2.2 sí reportó este error con detalle claro).
- Se probó exhaustivamente para aislar un problema posterior: Godot (probado en las versiones 4.2.2, 4.3 y 4.4) falla al exportar con el mensaje genérico `"Cannot export project with preset Android due to configuration errors:"` **sin ningún detalle** después de resolver el keystore. Se descartó, uno por uno: contenido del proyecto (falla igual con un proyecto vacío sin scripts), versión del motor (3 versiones probadas), ausencia de pantalla virtual (se probó con Xvfb), y distintas variantes del `export_presets.cfg`.

**Archivos afectados:**
- `.github/workflows/build-android.yml` (reescrito varias veces durante la depuración)
- `game/export_presets.cfg`
- `game/project.godot`

**Cómo verificar:**
- Ver el historial de ejecuciones en la pestaña "Actions" del repo en GitHub — quedan ~22 intentos documentados con distintos diagnósticos.

**Costo:** $0.

**Pendientes / notas:**
- ⚠️ **La generación automática de APK vía GitHub Actions está bloqueada** por lo que parece ser un bug real de Godot en la validación previa a exportar Android (el mensaje de error queda vacío). No se encontró aún la causa exacta ni un caso reportado idéntico en la comunidad.
- **Propuesta pendiente de aprobación del usuario:** mientras se investiga el bug de Android, generar una compilación **Web (HTML5)** en su lugar — Godot exporta a Web de forma mucho más simple/confiable (sin SDK de Android, sin firma, sin Gradle), y el resultado se puede abrir directo en el navegador del celular para probar el prototipo sin instalar nada. No reemplaza al APK final, es solo para desbloquear las pruebas del gray-box mientras se resuelve el tema de Android.

## [2026-08-17] Fase 0 — Arranque del proyecto

**Qué se hizo:**
- Se definió el nombre del juego: **Mina Wiki Idle**.
- Se armó el Documento de Diseño del Juego (GDD) inicial con las mecánicas conversadas: cadena de producción (Minero → Ascensorista → Recolector), sistema de potenciadores (5 niveles, 3 tipos de efecto), 3 minas iniciales para el MVP, sistema de monedas, mecánica de anuncios recompensados, y ranking en dos etapas (prestigio → premios reales).
- Se creó la estructura base del repositorio (carpetas `docs/`, `game/`, `.github/workflows/`).
- Se dejó anotado como pendiente y de alto riesgo el estado de la cuenta de desarrollador de Google Play existente (baneada permanentemente hace tiempo, en proceso de posible reactivación).

**Archivos afectados:**
- `README.md` (nuevo)
- `BITACORA.md` (nuevo)
- `docs/GDD.md` (nuevo)
- `game/.gitkeep` (nuevo, placeholder hasta Fase 1)
- `.github/workflows/` (carpeta creada, aún sin flujo activo)

**Cómo verificar:**
- Este mismo archivo y `docs/GDD.md` reflejan el diseño acordado por chat.
- No hay juego jugable todavía — eso corresponde a la Fase 1.

**Costo:** $0.

**Pendientes / notas:**
- ⚠️ **Cuenta de desarrollador de Google Play:** cuenta antigua ("wikiaplicaciones"/"wikiapps") con una app previamente baneada de forma permanente, motivo no recordado por el usuario. Google pide subir documentación de verificación para reactivarla. No hay garantía de que la reactivación sea aceptada. Plan B: crear cuenta nueva ($25 USD, pago único) si la reactivación no prospera. Este tema no bloquea el desarrollo del juego, solo la publicación final (Fase 6 en adelante).
- Falta definir valores numéricos exactos de los potenciadores (costos, multiplicadores por nivel) — se hará en la Fase 1 junto con el prototipo.
- Falta definir países de lanzamiento, lo cual afecta el diseño legal del ranking con premios reales (Fase 8) — decisión pospuesta por el usuario.
- Nombres de monedas del GDD (ver abajo) son un borrador; el usuario puede ajustarlos.
