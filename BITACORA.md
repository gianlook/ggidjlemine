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
