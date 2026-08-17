# Mina Wiki Idle

Juego móvil (Android) tipo **idle/incremental** en 2D, con arte estilo caricatura, sobre un minero que hace crecer su mina. Pensado para publicarse en **Google Play Store**, con **anuncios** como principal fuente de ingresos y un **ranking de jugadores** (primero solo por prestigio, más adelante con premios).

Este repositorio es la fuente única de verdad del proyecto: código, arte, documentación de diseño y bitácora de avance.

## Estado actual

🟡 **Fase 0 — Arranque del proyecto.** Repositorio recién estructurado, sin juego programado todavía. Ver [`BITACORA.md`](./BITACORA.md) para el detalle de avances y [`docs/GDD.md`](./docs/GDD.md) para el diseño completo del juego.

## Cómo está organizado el repo

```
/docs        → Documento de diseño del juego (GDD), notas de decisiones
/game        → Proyecto Godot 4 (el juego en sí) — se llena en la Fase 1
/.github/workflows → Compilación automática (CI) a APK/AAB en la nube
BITACORA.md  → Historial de avances, fase por fase
README.md    → Este archivo
```

## Stack técnico (resumen)

- **Motor:** [Godot 4](https://godotengine.org/) (gratis, sin regalías, ideal para 2D).
- **Lenguaje:** GDScript (similar a Python, pensado para principiantes).
- **Control de versiones / código en la nube:** GitHub (este repo).
- **Compilación a APK/AAB:** GitHub Actions (se compila en la nube, no requiere instalar nada en el celular ni en una PC).
- **Anuncios:** Google AdMob.
- **Ranking / datos en la nube:** Firebase (capa gratuita) o Google Play Games Services, a definir en la fase correspondiente.
- **Publicación:** Google Play Console (única cuenta de desarrollador; costo único de $25 USD cobrado por Google).

## Filosofía de trabajo de este repo

Cada fase o funcionalidad se planea, se aprueba y **luego** se ejecuta. Cada vez que se completa algo, queda una entrada nueva en `BITACORA.md` con qué se hizo, qué archivos cambiaron y cómo verificarlo — para poder auditar el avance en cualquier momento futuro.
