# Documento de Diseño del Juego (GDD) — Mina Wiki Idle

> **Estado: borrador v1 (Fase 0).** Todo lo marcado como "TBD" o "pendiente" se define en fases futuras. Este documento se actualiza a medida que avanza el proyecto — es la referencia oficial del diseño.

## 1. Concepto

Juego **idle/incremental** en 2D, estilo caricatura (no realista), sobre un minero que hace crecer su mina. El jugador mejora una cadena de producción, la mina sigue generando dinero aunque no esté jugando (ganancia inactiva), y puede acelerar su progreso viendo anuncios.

- **Plataforma:** Android (Google Play Store).
- **Género:** Idle / incremental / tycoon de minería.
- **Estilo visual:** 2D, dibujo/caricatura, con animaciones pequeñas (no gráficos realistas). Arte 100% original, sin copiar diseños de juegos existentes.
- **Público objetivo:** jugadores casuales de juegos idle, sesiones cortas y frecuentes.
- **Monetización principal:** publicidad (banner, intersticial, recompensada). Posible compra opcional (IAP) a evaluar más adelante, no obligatoria para el MVP.

## 2. Cadena de producción (loop principal)

```
Minero  →  Ascensorista  →  Recolector  →  Almacén (Dinero)
(extrae)    (transporta)     (junta y      (se suma al total)
                              deposita)
```

- **Minero:** extrae material en la parte baja de la mina.
- **Ascensorista:** recibe el material del minero y lo sube.
- **Recolector:** recoge lo que bajó el ascensorista y lo lleva al almacén, convirtiéndose en dinero.

Cada rol es un **puesto de trabajo mejorable de forma independiente** (se le puede subir de nivel para que produzca/transporte más rápido y más cantidad).

## 3. Potenciadores

Cada uno de los 3 roles (Minero, Ascensorista, Recolector) tiene su propio **Potenciador**, con **5 niveles**. Cada nivel de cada potenciador aplica **uno** de estos 3 tipos de efecto (a distribuir por rol/nivel — tabla de valores exactos: **TBD, se refina jugando el prototipo**):

| Efecto | Qué hace |
|---|---|
| ⚡ Velocidad | El rol produce/transporta más rápido |
| 💸 Reducción de costo | Baja el costo de la próxima mejora de ese rol |
| ✖️ Multiplicador de ganancia | Multiplica el dinero generado por ese rol |

### Regla clave: manual → automático (implementada en Fase 1)

Mientras el Potenciador de un rol esté **por debajo del nivel 5**, ese rol **no trabaja solo**: el jugador debe tocar un botón "Trabajar" para que produzca/transporte/cobre. Al llegar al **nivel 5 (máximo)**, ese rol pasa a trabajar **automáticamente**, sin necesidad de tocar. Esta regla se evalúa **por separado para cada uno de los 3 roles** — pueden estar unos en automático y otros todavía en manual.

Valores placeholder implementados (`GameManager.gd`):
- Costo de subir un nivel de potenciador: `50 × 3^(nivel-1)`.
- Cada nivel multiplica x1.5 la capacidad/producción de ese rol (`1.5^(nivel-1)`).

### Cadena de producción (modelo de "cuellos de botella")

El material fluye en 3 etapas, cada una limitada por la capacidad del rol correspondiente — igual que en la vida real, de nada sirve que el minero extraiga mucho si el ascensorista no da abasto para subirlo:

1. **Minero** llena un buffer con material extraído de los pisos desbloqueados.
2. **Ascensorista** mueve material de ese buffer hacia arriba, limitado por su capacidad.
3. **Recolector** convierte el material de arriba en dinero, limitado por su capacidad.

Si un rol está en modo manual, esa etapa específica solo avanza cuando el jugador la toca (cada toque equivale a ~1 segundo de trabajo de esa etapa).

## 4. Monedas (borrador — nombres editables)

| Moneda | Uso | Nombre propuesto |
|---|---|---|
| Moneda principal | Se gana con la producción normal de la mina, se usa para comprar mejoras | **Dinero** |
| Tasa de ganancia inactiva | No es una moneda en sí, es el "$/seg" que sigue generando aunque no juegues | Dinero inactivo |
| Moneda de prestigio | Se obtiene al "reiniciar" una mina agotada a cambio de bonificaciones permanentes | **Cristales** (nombre a confirmar — evitar términos usados por juegos de referencia) |

Formato de números grandes: sistema estándar de sufijos (K, M, B, T, luego aa, ab, ac…), usado ampliamente en el género — a definir el look final en Fase 1/2.

## 5. Minas (contenido, alcance MVP)

Para la primera versión publicada se incluyen **3 minas temáticas**, cada una desbloqueada al completar cierto progreso en la anterior:

1. **Mina de Carbón** (inicial)
2. **Mina de Cobre**
3. **Mina de Plata**

Más minas (oro, rubíes, diamantes, etc.) se agregan en actualizaciones posteriores al lanzamiento, como contenido para mantener enganchado al jugador a largo plazo.

### Sistema de pisos (implementado en Fase 1)

Cada mina no tiene un único "Minero": tiene **50 pisos**, cada uno con su propio minero. Los pisos se desbloquean en orden (no se puede saltar al piso 10 sin haber desbloqueado el 9). Por eso existe el Ascensorista: su función es bajar a recoger el material de todos los pisos activos y subirlo.

Valores placeholder implementados (`GameManager.gd`, prototipo de la mina de Carbón):
- Costo de desbloquear el piso 1: 10 (placeholder). Cada piso siguiente cuesta **×1.65** el anterior.
- Producción del piso 1: 1/seg (placeholder). Cada piso siguiente produce **×4.5** el anterior.
- Por rendimiento en celular, la interfaz no lista los 50 pisos a la vez: muestra los últimos desbloqueados + el próximo disponible.

Con este crecimiento (x4.5 por piso, 50 pisos), los números se vuelven enormes rápido — por eso el juego usa formato abreviado desde el prototipo (K, M, B, T, Qa, Qi... y así sucesivamente).

## 6. Publicidad (monetización)

| Tipo de anuncio | Dónde aparece | Objetivo |
|---|---|---|
| **Recompensado (rewarded)** | Botón "Ver anuncio → x2 ganancia por 30 min" | Mecánica central: el jugador elige verlo a cambio de un beneficio claro |
| Intersticial | En transiciones naturales (ej. cambiar de mina), con frecuencia limitada | Ingreso pasivo sin frustrar al jugador |
| Banner | Zona fija no intrusiva en menús | Ingreso base constante |

Regla de diseño: **nunca** interrumpir una acción a mitad de camino ni forzar anuncios sin beneficio a cambio — esto además ayuda a cumplir políticas de Google Play sobre anuncios engañosos o intrusivos.

## 7. Ranking / Leaderboard

**Etapa A (lanzamiento):** ranking global por progreso/prestigio. Recompensa: solo la satisfacción de aparecer (reconocimiento, insignias visuales). Sin costo, usando Google Play Games Services o Firebase (capa gratuita).

**Etapa B (cuando haya ingresos por publicidad):** premios reales para los primeros puestos. Pendiente definir:
- Países de lanzamiento (afecta legislación de sorteos/concursos).
- Mecanismo de entrega de premios y reglas oficiales ("no purchase necessary", transparencia, edad mínima, etc.).
- Presupuesto disponible en base a ingresos reales de ads.

## 8. Consideraciones de política de Google Play (resumen, se amplía en fases posteriores)

- Anuncios recompensados deben ser claramente opcionales y no engañosos.
- Evitar mecánicas que se parezcan a apuestas/loot boxes con valor monetario real.
- Un ranking con premios reales puede requerir reglas legales de concurso — no lanzar sin resolver esto (Etapa B).
- Cuenta de desarrollador debe cumplir verificación de identidad vigente (ver `BITACORA.md`, nota sobre cuenta existente).
- Apps nuevas de cuentas personales deben pasar por pruebas cerradas (mínimo 12 testers, 14 días) antes de producción.

## 9. Roadmap resumido

Ver fases completas en la conversación con Claude / futuras entradas de `BITACORA.md`. Resumen:

0. Arranque del repo y diseño (este documento) ✅
1. Prototipo jugable (loop principal + 1 mina)
2. Arte final estilo caricatura + animaciones
3. Sistema idle completo (offline, prestigio, 3 minas)
4. Integración de anuncios (AdMob)
5. Ranking (Etapa A)
6. Cuenta Google Play + ficha de tienda + ASO
7. Publicación (cierre técnico y de políticas)
8. Ranking con premios (Etapa B)
9. Mantenimiento y actualizaciones
