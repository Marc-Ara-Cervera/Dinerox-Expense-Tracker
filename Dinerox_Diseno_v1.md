# DineroX — Documento de Diseño v1.0

> **Estado**: Documento de referencia para implementación.
> **Última actualización**: 29 abril 2026
> **Autor**: Marc + sesiones de diseño con Claude

---

## 1. Visión y filosofía

### Qué es DineroX

App móvil personal de finanzas para Android. Single-user. Sin conexión bancaria.
La app es un **espejo manual** de la realidad financiera del usuario: él mete los datos, la app los organiza, los visualiza y (en v1.1+) un asesor IA opina sobre ellos.

### Por qué entrada manual

Tras validar técnicamente que la conexión PSD2 con Trade Republic no es viable (no integrado en Enable Banking ni en otros agregadores accesibles para uso personal), se ha pivotado a un modelo manual con **revisión nocturna**.

Este pivote no es un Plan B inferior. Apps premium como YNAB se basan exactamente en este modelo: **meter cada gasto a mano genera consciencia financiera**. La revisión nocturna se convierte en un ritual diario que **es la diferencia clave** frente a apps tipo Money Manager genéricas.

### Filosofía de huchas mentales

El dinero del usuario está físicamente en una o varias **cuentas** (TR, efectivo, cuenta vieja...). DineroX permite **etiquetarlo mentalmente** en **huchas** (Viaje, Fondo de Emergencia, Coche...) sin mover ningún dinero realmente. Es contabilidad cognitiva, no bancaria.

```
CUENTAS (dónde está)              HUCHAS (para qué es)
─────────────────────             ─────────────────────
💳 Trade Republic    1.500€       🏖️  Viaje Japón     300€
💵 Efectivo            50€       🚨 Emergencia        500€
🏦 BBVA viejo         100€       💸 Disponible        850€
─────────────────────             ─────────────────────
Total                1.650€       Total              1.650€
```

Las dos vistas suman lo mismo. Son del mismo dinero.

---

## 2. Decisiones tomadas

| Decisión | Valor |
|---|---|
| Plataforma | Android (Flutter) |
| Dispositivo objetivo | Vivo X200 Ultra |
| Usuarios | Single-user (solo Marc) |
| Conexión bancaria | **No** (descartada tras validación) |
| Entrada de datos | Manual + revisión nocturna |
| Modelo dinero | Saldo + movimientos (estilo YNAB) |
| Huchas | Mentales (etiquetas, no transferencias reales) |
| Cuentas | Múltiples (con autoasignación si solo hay 1) |
| Asesor IA | DeepSeek vía BYOK (Bring Your Own Key) |
| Asesor IA en v1.0 | Solo guardado de API key, no funcional |
| DB local | SQLite con `drift` |
| Storage seguro | `flutter_secure_storage` (Keystore Android) |
| Notificaciones | `flutter_local_notifications` (sin servidor) |
| Moneda principal | EUR (€) |
| Idioma principal | Español (con preparación para inglés) |
| Tema | Claro / Oscuro / Auto |

---

## 3. Stack técnico

```
┌─────────────────────────────────────────────────────┐
│  Flutter (Dart)                                     │
│  ├─ drift                  → ORM sobre SQLite       │
│  ├─ flutter_secure_storage → API key cifrada        │
│  ├─ flutter_local_notif    → Recordatorio nocturno  │
│  ├─ provider | riverpod    → State management       │
│  ├─ go_router              → Navegación             │
│  └─ http | dio             → Cliente DeepSeek (v1.1)│
└─────────────────────────────────────────────────────┘
```

**State management**: a decidir entre `provider` (más simple) o `riverpod` (más potente, recomendado).

**Estructura de carpetas propuesta**:

```
lib/
├─ main.dart
├─ app/                  → Configuración global, theme, router
├─ core/                 → Utilidades, formatters, constantes
├─ data/
│   ├─ database/         → drift: schema, DAOs
│   ├─ models/           → Entidades de dominio
│   └─ repositories/     → Acceso a datos
├─ features/
│   ├─ onboarding/
│   ├─ dashboard/
│   ├─ accounts/
│   ├─ jars/             → Huchas
│   ├─ movements/
│   ├─ categories/
│   ├─ stats/            → Placeholder en v1.0
│   ├─ profile/
│   └─ night_review/     → Pantalla especial revisión
└─ shared/               → Widgets reutilizables
```

---

## 4. Naming y convenciones

### Nomenclatura del producto (en UI)

| Concepto | Término en UI |
|---|---|
| App | DineroX |
| Cuenta bancaria/efectivo | **Cuenta** (no "banco") |
| Hucha mental | **Hucha** (no "frasco" ni "jar") |
| Movimiento financiero | **Movimiento** |
| Asesor IA | **Finny** (mantener identidad del mockup) |
| Categoría | **Categoría** |

**Importante**: usar SIEMPRE los mismos términos en toda la app. El mockup mezclaba "frascos"/"huchas" y "savings jar"/"hucha" — eliminar.

### Convenciones de código

- Idioma del código: **inglés** (clases, variables, funciones)
- Idioma de strings de UI: **español** (con archivo de internacionalización para futuro inglés)
- Money: usar siempre **`int` en céntimos** internamente, formatear a euros solo al mostrar
- Fechas: ISO 8601 en DB, formato local en UI
- IDs: UUID v4 para entidades

---

## 5. Modelo de datos

Entidades y relaciones, **sin SQL**.

### 5.1 Cuenta (`Account`)

Donde el usuario tiene dinero físicamente.

```
Account
├─ id              UUID
├─ name            String          ej: "Trade Republic"
├─ icon            String          ej: "credit_card", "cash", "bank"
├─ initial_balance int (céntimos)  saldo cuando se creó la cuenta
├─ created_at      DateTime
└─ archived        bool            permite ocultar sin borrar
```

**Saldo actual** = `initial_balance + suma(movimientos asociados)`

### 5.2 Hucha (`Jar`)

Etiqueta mental sobre el dinero.

```
Jar
├─ id                    UUID
├─ name                  String
├─ icon                  String
├─ goal_amount           int? (céntimos, opcional)
├─ goal_date             DateTime? (opcional)
├─ exclude_from_available bool      ver punto importante abajo
├─ created_at            DateTime
└─ archived              bool
```

**Hucha "Disponible"**: no se almacena como Jar, es un cálculo:

```
Disponible = saldo total − suma(huchas con exclude_from_available)
```

**Por qué**: La hucha "Disponible" es la que cambia constantemente con cada gasto, no necesita estado propio.

### 5.3 Categoría (`Category`)

Clasifica los gastos/ingresos.

```
Category
├─ id          UUID
├─ name        String
├─ icon        String
├─ color       String (hex)
├─ type        Enum: expense | income | both
└─ archived    bool
```

**Categorías por defecto** (creadas en primera apertura):

| Icono | Nombre | Tipo |
|---|---|---|
| 🍔 | Comida | expense |
| 🚗 | Transporte | expense |
| 🏠 | Vivienda | expense |
| 🎮 | Ocio | expense |
| 💊 | Salud | expense |
| 📚 | Formación | expense |
| 👕 | Compras | expense |
| 💼 | Nómina | income |
| 💰 | Otros ingresos | income |
| 🔄 | Transferencia | both |

### 5.4 Movimiento (`Movement`)

Cada operación financiera.

```
Movement
├─ id              UUID
├─ amount          int (céntimos)        siempre positivo
├─ type            Enum: expense | income | transfer
├─ date            DateTime
├─ note            String (opcional)
├─ account_id      UUID (cuenta principal)
├─ to_account_id   UUID? (solo si type = transfer)
├─ category_id     UUID? (no aplica en transfer)
├─ jar_id          UUID? (a qué hucha afecta, opcional)
└─ created_at      DateTime
```

**Reglas**:

- **expense**: resta de `account_id`. Si `jar_id` → resta de la hucha.
- **income**: suma a `account_id`. Si `jar_id` → suma a la hucha. Si no, va a Disponible.
- **transfer**: resta de `account_id`, suma a `to_account_id`. Saldo total no cambia.

### 5.5 Mensajes del Asesor (`AssistantMessage`) — v1.1

Reservada en schema desde v1.0 para no migrar luego.

```
AssistantMessage
├─ id          UUID
├─ role        Enum: user | assistant
├─ content     String
├─ created_at  DateTime
└─ session_id  UUID  agrupa conversaciones
```

### 5.6 Configuración (`Settings`)

Tabla de un solo registro (key-value sería más flexible, pero overkill).

```
Settings
├─ currency               String   default: "EUR"
├─ language               String   default: "es"
├─ theme                  Enum: light | dark | system
├─ night_review_enabled   bool     default: true
├─ night_review_time      Time     default: 21:00
├─ deepseek_api_key_set   bool     valor real en SecureStorage
├─ onboarding_completed   bool
└─ first_launch_at        DateTime
```

---

## 6. Mapa de navegación

```
APP START
   │
   ├─ ¿Onboarding completado?
   │    No → Onboarding (3 pantallas)
   │    Sí → Inicio
   │
   └─ Bottom Nav (5 pestañas):
        🏠 Inicio · 💰 Huchas · ➕ Añadir · 📊 Stats · 👤 Perfil

NOTIFICACIÓN 21:00 → Modal Revisión Nocturna
```

### Diagrama detallado

```
ONBOARDING
  ├─ Paso 1: Bienvenida + filosofía 1 frase
  ├─ Paso 2: Crear primera cuenta (nombre, icono, saldo inicial)
  └─ Paso 3: Listo → Inicio

🏠 INICIO (Dashboard)
  ├─ Saldo disponible (grande)
  ├─ [+ Añadir]   → Modal: Añadir movimiento
  ├─ [↔ Mover]    → Modal: Transferencia entre cuentas
  ├─ Resumen "Por cuenta"   → tap → Lista cuentas (en Perfil)
  ├─ Resumen "Flujo del mes"
  ├─ Lista "Recientes"
  │    ├─ tap movimiento → Detalle movimiento
  │    └─ "Ver todo"      → Lista completa de movimientos
  └─ 🔔 esquina sup. dcha

💰 HUCHAS
  ├─ Total ahorrado
  ├─ Lista de huchas (tarjetas con progreso)
  │    ├─ tap → Detalle hucha
  │    └─ ⋮ → Editar / Eliminar / Mover dinero
  └─ [+ Nueva hucha] → Crear hucha

➕ AÑADIR (modal a pantalla completa)
  ├─ Toggle: Gasto / Ingreso / Transferencia
  ├─ Importe (teclado numérico custom)
  ├─ Categoría → Selector de categoría
  ├─ Cuenta (auto si solo hay 1) → Selector
  ├─ (si transfer) Cuenta destino
  ├─ Hucha (opcional, default Disponible)
  ├─ Fecha (default hoy) → Picker
  ├─ Nota (opcional)
  └─ [Guardar] → cierra, vuelve con toast

📊 ESTADÍSTICAS [v1.0 = placeholder]
  └─ "Próximamente" + ilustración

👤 PERFIL
  ├─ 🏦 Mis Cuentas → Lista cuentas
  │    ├─ + Nueva → Crear/Editar cuenta
  │    └─ tap → Editar/Eliminar
  ├─ 🏷️  Categorías → Gestionar categorías
  ├─ 🤖 Asesor IA → Config API key DeepSeek
  ├─ 🎨 Apariencia → Tema, idioma, moneda
  ├─ 🔔 Notificaciones → Hora revisión nocturna
  └─ ℹ️  Acerca de → Versión, créditos
```

---

## 7. Pantallas v1.0 (catálogo completo)

Listado completo. Cada pantalla con: propósito, contenido, acciones.

### 7.1 Onboarding (3 pantallas)

**O1 — Bienvenida**
- Logo, nombre "DineroX"
- Frase: "Toma el control de tu dinero. Sin conectar bancos. Sin complicaciones."
- Botón [Empezar]

**O2 — Crear primera cuenta**
- Form: nombre cuenta, icono, saldo actual
- Texto: "¿Dónde tienes tu dinero ahora?"
- Botón [Continuar]

**O3 — Listo**
- "Todo listo, Marc"
- "Cada noche a las 21:00 te recordaremos repasar el día"
- Botón [Empezar a usar DineroX] → Inicio

### 7.2 Inicio (Dashboard)

**Propósito**: vista general 1-tap. Acción más común a 1 toque.

**Contenido**:
- Header: avatar + "Finanzas" + 🔔
- Tarjeta principal:
  - Label "SALDO DISPONIBLE"
  - Importe grande
  - Variación del mes (% verde/rojo)
  - Botones [+ Añadir] [↔ Mover]
- Tarjeta "Cuentas" (mini-resumen):
  - Lista compacta (max 3 cuentas + "Ver todas")
- Tarjeta "Flujo de Caja" del mes:
  - Ganado +X€
  - Gastado -Y€
- Sección "Movimientos Recientes":
  - Últimos 5 movimientos
  - Botón "Ver todo"

**Estado vacío** (primera apertura):
- "Aún no hay movimientos"
- Botón grande [+ Añadir tu primer movimiento]

### 7.3 Lista completa de movimientos

**Propósito**: ver historial filtrable.

**Contenido**:
- Filtros chips: Hoy · Semana · Mes · Todos
- Filtros adicionales (botón filtro): por cuenta, categoría, hucha
- Lista agrupada por fecha
- Cada item: icono categoría, nombre, hora, importe, badges (cuenta, hucha)
- Tap → Detalle movimiento

### 7.4 Detalle de movimiento

**Propósito**: ver datos completos, editar o borrar.

**Contenido**:
- Importe grande
- Tipo (chip)
- Fecha y hora
- Cuenta
- Categoría
- Hucha (si aplica)
- Nota (si la hay)
- Botones [Editar] [Eliminar]

**[Eliminar]** → modal de confirmación.

### 7.5 Añadir / Editar movimiento

**Propósito**: registro rápido de movimiento. La pantalla más usada de toda la app.

**Optimizaciones**:
- Aparece como modal full-screen
- Foco automático en el importe
- Teclado numérico custom (sin necesidad de teclado normal)
- Cuenta auto-seleccionada si solo hay 1
- Categoría se recuerda la última usada

**Contenido**:
- Toggle Gasto / Ingreso / Transferencia
- Importe (teclado numérico grande)
- Selector categoría (no aplica en Transferencia)
- Selector cuenta
- (si Transferencia) Selector cuenta destino
- Selector hucha (opcional) (no aplica en Transferencia)
- Fecha (default hoy)
- Nota (opcional)
- [Guardar Movimiento]

### 7.6 Selector de categoría

**Propósito**: elegir categoría visualmente.

**Contenido**:
- Grid 4 columnas con iconos + nombres
- Búsqueda en la parte superior
- Botón al final: [+ Nueva categoría]

### 7.7 Selector de cuenta / hucha / icono

Modales similares — listas con tap para seleccionar.

### 7.8 Huchas

**Propósito**: ver todas las huchas y su progreso.

**Contenido**:
- Header: "Ahorros Totales" + suma de huchas + variación
- Lista tarjetas:
  - Icono
  - Nombre
  - Subtítulo (nota corta)
  - Importe actual / objetivo
  - Barra de progreso
  - Menú ⋮ (Editar, Eliminar, Mover dinero)
- FAB [+] crear nueva hucha

**Estado vacío**:
- "Crea tu primera hucha"
- Sugerencias: "Fondo de emergencia · Vacaciones · Casa"

### 7.9 Detalle de hucha

**Propósito**: ver hucha individual y movimientos asociados.

**Contenido**:
- Tarjeta hucha con progreso
- Datos: meta, fecha objetivo, días restantes
- Botón [Mover dinero] (entrar/sacar de la hucha)
- Lista movimientos asociados a esta hucha
- Botón [Editar hucha] / [Eliminar hucha]

### 7.10 Crear / Editar hucha

**Contenido** (basado en mockup):
- Nombre + selector de icono
- Objetivo de ahorro (opcional)
- Saldo inicial (opcional)
- Fecha objetivo (opcional)
- Toggle "Excluir del Saldo Disponible"
  - Texto explicativo: "Si se activa, este dinero no aparecerá como disponible para gastar"
- [Guardar hucha]

### 7.11 Mover dinero entre huchas

**Propósito**: reasignar dinero entre huchas (no entre cuentas).

**Contenido**:
- De hucha → A hucha
- Importe
- Fecha
- Nota
- [Confirmar]

### 7.12 Transferencia entre cuentas

**Propósito**: registrar movimiento de dinero entre cuentas físicas (ej: sacar efectivo).

**Contenido**:
- De cuenta → A cuenta
- Importe
- Fecha
- Nota
- [Confirmar]

### 7.13 Mis Cuentas

**Propósito**: gestionar cuentas (crear, editar, archivar, ver saldo).

**Contenido**:
- Lista tarjetas:
  - Icono + nombre
  - Saldo actual (grande)
  - Subtítulo: "Última actualización"
- Tap → Editar
- Botón [+ Nueva cuenta]

### 7.14 Crear / Editar cuenta

**Contenido**:
- Nombre + icono
- Saldo actual (modificable)
- Botón [Guardar] / [Archivar] / [Eliminar]

**Borrar cuenta** con movimientos → modal: "Esta cuenta tiene X movimientos. ¿Qué quieres hacer?"
- [Archivar] (recomendado, mantiene histórico)
- [Eliminar todo] (destructivo, requiere confirmación extra)

### 7.15 Gestión de categorías

**Contenido**:
- Lista categorías con icono, nombre, color, tipo
- Drag & drop para reordenar (opcional v1.0)
- Tap → Editar
- Botón [+ Nueva]

### 7.16 Crear / Editar categoría

- Nombre, icono, color, tipo
- [Guardar] / [Eliminar]

### 7.17 Ajustes — Asesor IA

**Propósito**: configurar API key de DeepSeek.

**Contenido**:
- Campo "API Key de DeepSeek" (input password)
- Botón [Probar conexión] → llamada de test, muestra resultado
- Texto explicativo: cómo obtener una API key (link a DeepSeek)
- Estado: ✓ Configurado / ⚠ No configurado
- En v1.0: solo guarda. La función se usa en v1.1.

### 7.18 Ajustes — Apariencia

- Selector tema: Claro / Oscuro / Sistema
- Selector idioma: Español / English (preparado, ES en v1.0)
- Selector moneda: € / $ / £ ...

### 7.19 Ajustes — Notificaciones

- Toggle "Revisión nocturna activada"
- Time picker: hora de la notificación (default 21:00)
- (Opcional v1.0) Toggle "Notificación al recibir nómina prevista"

### 7.20 Ajustes — Acerca de

- Versión app
- Créditos
- Link a GitHub (opcional)
- Link a privacidad (texto breve: "Todos los datos se guardan en tu dispositivo")

### 7.21 Estadísticas (placeholder)

**v1.0**: pantalla con ilustración + texto "Próximamente". Reservada para no rediseñar nav después.

### 7.22 Revisión nocturna ⭐

Sección 8 dedicada — es la pantalla más importante del producto.

---

## 8. Flujo de revisión nocturna ⭐

**Esto es el corazón de DineroX.** No es solo una pantalla — es un ritual.

### Disparador

Notificación local programada a la hora configurada (default 21:00).

```
🔔 DineroX
"Buenas noches Marc. ¿Repasamos el día?"
```

Tap en la notificación → abre la app directamente en el modal de Revisión Nocturna (no en Inicio).

### Pantalla "Revisión Nocturna"

**Diseño**: distinto al resto de la app. Es un ritual, no una operación cualquiera.

**Estructura propuesta**:

```
┌─────────────────────────────────────────┐
│   🌙  Revisión del día                  │
│   Martes, 29 de abril                   │
│   ────────────────────────              │
│                                          │
│   Hoy has registrado 3 movimientos      │
│   Total gastado: -23,80 €                │
│   Total ingresado: 0 €                   │
│                                          │
│   ┌─────────────────────────────┐       │
│   │ 🍔 Mercadona       -18,30 € │       │
│   │ Comida · TR         18:42   │       │
│   │ [✓] [✏️] [🗑️]                │       │
│   └─────────────────────────────┘       │
│                                          │
│   ┌─────────────────────────────┐       │
│   │ ☕ Café               -1,80 │       │
│   │ Comida · Efectivo   09:15   │       │
│   │ [✓] [✏️] [🗑️]                │       │
│   └─────────────────────────────┘       │
│                                          │
│   [+ Añadir movimiento que falta]       │
│                                          │
│   ─────────────────                      │
│                                          │
│   Saldo al cerrar el día: 1.626,20 €    │
│                                          │
│   [Cerrar el día]                        │
└─────────────────────────────────────────┘
```

### Comportamiento

- Cada movimiento del día tiene 3 acciones rápidas:
  - **✓ Correcto**: marca como revisado (visual: tick verde, ya no aparece como pendiente)
  - **✏️ Editar**: abre Editar movimiento
  - **🗑️ Borrar**: confirma y elimina
- El botón **[+ Añadir movimiento que falta]** abre el formulario de añadir, pre-rellenado con la fecha de hoy
- El botón **[Cerrar el día]** marca todos como revisados y cierra el modal

### Qué pasa si el usuario ignora la notificación

- La revisión queda pendiente (no caduca)
- Al día siguiente, en el dashboard hay un banner: *"Tienes 2 días sin revisar. ¿Repasamos?"*
- Tras 7 días, banner más fuerte (no romper la dignidad de Marc, pero recordar)

### Estado "todo correcto"

Si no hubo movimientos hoy:

```
🌙 Revisión del día
Martes, 29 de abril

Hoy no has registrado movimientos.

¿Te has olvidado de algo, o ha sido un día tranquilo?

[+ Añadir movimiento]    [Día tranquilo, cerrar]
```

### Filosofía

Esta pantalla **no es para informar**, es para **forzar consciencia**. Por eso es modal, por eso es un ritual, por eso tiene su propio look.

---

## 9. Roadmap por versiones

### v1.0 — "Diario de movimientos con huchas"

Todo lo descrito en este documento. Sin asesor IA funcional, sin estadísticas, sin reconciliación.

**Definición de "terminado"**: Marc usa la app cada noche durante 14 días seguidos sin que falte una funcionalidad crítica.

### v1.1 — Asesor IA Finny

- Implementación funcional del chat con DeepSeek
- Acceso del LLM a los datos del usuario (gastos, huchas, categorías)
- Sugerencias contextuales en el dashboard
- Insights automáticos en revisión nocturna ("Hoy has gastado un 30% más que tu media de martes")

### v1.2 — Estadísticas

- Gráfico de evolución de saldo
- Gasto por categoría (donut)
- Comparativa mensual
- Filtros temporales (semanal/mensual/anual)

### v1.3 — Reconciliación

- Pantalla "¿Cuadra con la realidad?" cada N días
- Usuario mete saldo real de TR
- App detecta diferencia y guía a localizar el movimiento olvidado

### v1.4+ — Backlog

- Movimientos recurrentes (nómina automática)
- Exportar a CSV
- Backup / restore (Google Drive)
- Widgets de pantalla principal
- Modo familiar (multi-usuario) — si Amparo se anima

---

## 10. Plan de implementación por hitos

Hitos pequeños, demostrables, no acumulativos. Cada uno tiene un criterio de "hecho" claro.

### H0 — Setup proyecto

- Proyecto Flutter inicializado
- Repositorio Git con `.gitignore`
- Dependencias instaladas (drift, secure_storage, notifications, router)
- Ejecuta hola mundo en el Vivo X200 Ultra

**Hecho cuando**: aparece "DineroX" en la pantalla del Vivo.

### H1 — Modelo de datos

- Schema de drift definido (tablas de las 6 entidades)
- Migración inicial
- DAOs básicos (CRUD)
- Categorías por defecto se crean al primer inicio

**Hecho cuando**: tests pasan al crear/leer/borrar entidades.

### H2 — Onboarding + crear primera cuenta

- Pantallas O1, O2, O3
- Persiste la cuenta creada
- Marca onboarding_completed

**Hecho cuando**: Marc abre la app por primera vez, crea TR con saldo 1500€, llega al Dashboard vacío.

### H3 — Añadir movimiento (gasto/ingreso)

- Pantalla Añadir movimiento (sin transferencia todavía)
- Selector de categoría (con las default)
- Guardado en DB
- Toast de confirmación

**Hecho cuando**: Marc registra "Café -1,80€ Comida" y aparece en la DB.

### H4 — Dashboard básico

- Saldo total (calculado)
- Lista de últimos 5 movimientos
- Botón [+ Añadir] funcional
- Estado vacío bonito

**Hecho cuando**: Marc ve su saldo y sus últimos movimientos.

### H5 — Lista completa + Detalle + Editar + Borrar

- Pantalla "Ver todo"
- Detalle de movimiento
- Editar movimiento (reusa pantalla de añadir)
- Borrar con confirmación

**Hecho cuando**: Marc puede corregir un movimiento mal metido.

### H6 — Cuentas múltiples + Transferencia

- Pantalla Mis Cuentas
- Crear/editar/archivar
- Tipo "transfer" en movimientos
- Saldo por cuenta calculado

**Hecho cuando**: Marc crea "Efectivo" y registra una transferencia de TR a Efectivo.

### H7 — Huchas

- Pantalla Huchas con lista
- Crear/editar/borrar hucha
- Toggle excluir del disponible
- Asignar movimiento a hucha al crearlo
- Saldo "Disponible" calculado correctamente

**Hecho cuando**: Marc crea hucha "Viaje" con 300€ y ve el disponible bajar.

### H8 — Mover dinero entre huchas

- Pantalla mover dinero
- Refleja en saldos correctamente

### H9 — Notificaciones + Revisión nocturna

- Notificación programada 21:00
- Tap → modal de Revisión Nocturna
- Acciones rápidas (✓ ✏️ 🗑️)
- "Cerrar el día"

**Hecho cuando**: Marc recibe la notificación 3 días seguidos y la usa.

### H10 — Ajustes + Pulido

- Tema claro/oscuro
- API key DeepSeek (guardar, sin usar)
- Acerca de
- Iconos y polish visual

### H11 — Validación real

Marc usa la app cada día durante 14 días. Anota frustraciones. Se ajusta lo necesario.

**Solo después de H11 → empezar v1.1.**

---

## 11. Anexo — Cosas que recordar

### Lo que NO hay que hacer

- ❌ No empezar el chat de Finny en v1.0 — aunque los mockups lo muestren. La barra de "Pregúntale a Finny" no aparece.
- ❌ No conectar a ningún banco. Nunca. La app es manual por diseño.
- ❌ No diseñar gráficos avanzados antes de v1.2.
- ❌ No usar emojis Unicode hardcodeados como iconos en producción — usar Material Icons o sistema de iconos consistente.
- ❌ No mezclar nomenclatura: hucha, no frasco. Cuenta, no banco. Movimiento, no transacción.

### Patrones de Marc a tener presentes

- **Saturación**: si hay muchas pantallas/decisiones a la vez, simplificar
- **Abandono ante complejidad inesperada**: cada hito debe ser pequeño y demostrable
- **Done > perfect**: no perfeccionar H4 si pasa al uso. Pulido al final.
- **Visual sobre texto**: en la app, iconos > etiquetas largas

### Decisiones pendientes (no bloqueantes)

- [ ] Logo de DineroX (puede esperar a v1.0 publicada)
- [ ] State management: provider vs riverpod (decidir en H0)
- [ ] Si v1.0 sale a Play Store o se queda como APK personal
- [ ] Política exacta de privacidad (relevante solo si se publica)

### Verificación de nombre

"DineroX" no figura como app de finanzas existente en Android (verificado abril 2026). Si se decide publicar, confirmar package id único antes (`com.marc.dinerox` u otro).

---

## 12. Glosario rápido

| Término | Significado |
|---|---|
| **Cuenta** | Lugar físico donde está el dinero (TR, efectivo, etc.) |
| **Hucha** | Etiqueta mental sobre una porción del dinero total |
| **Disponible** | Saldo total menos huchas excluidas (no es una hucha real) |
| **Movimiento** | Cualquier operación: gasto, ingreso o transferencia |
| **Transferencia** | Movimiento entre dos cuentas propias (saldo total no cambia) |
| **Categoría** | Clasificación de gastos/ingresos (Comida, Nómina...) |
| **Revisión nocturna** | Ritual diario 21:00 de validar movimientos del día |
| **BYOK** | Bring Your Own Key (cada usuario aporta su API key) |
| **Finny** | Nombre del asesor IA (v1.1+) |

---

**Fin del documento — DineroX v1.0**
