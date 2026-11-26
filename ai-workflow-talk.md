# 🤖 De copiloto a compañero de equipo

### El flujo `/team-*` de desarrollo asistido por IA en **Application Proxy (AP)**

> 🎯 **Objetivo de la charla:** entender **qué** se ha metido en `.github/` y `.ai/`, **para qué** sirve cada pieza y **cómo** se usa el flujo de punta a punta con un ejemplo.

---

## 📑 Índice

| # | Sección | ⏱️ |
|---|---|---|
| 1 | [El problema](#1--el-problema) | 2' |
| 2 | [La idea en una imagen](#2--la-idea-en-una-imagen) | 2' |
| 3 | [Mapa de ficheros](#3--mapa-de-ficheros) | 3' |
| 4 | [Los 5 comandos](#4--los-5-comandos) | 5' |
| 5 | [🧪 Demo: feature fake de principio a fin](#5--demo-feature-fake-de-principio-a-fin) | 6' |
| 6 | [Caso real: ticket 15125273](#6--caso-real-ticket-15125273) | 1' |
| 7 | [Reglas de oro](#7--reglas-de-oro) | 1' |
| 8 | [Puntos abiertos](#8--puntos-abiertos-para-decidir-en-equipo) | 1' |
| 9 | [Chuleta](#9--chuleta-cheat-sheet) | — |

---

## 1. 😵 El problema

Una IA **sin contexto** es como un compañero nuevo que **cada mañana olvida todo**.

| ❌ Sin contexto | ✅ Con el nuevo flujo |
|---|---|
| Mete la feature en `cardadministrationengine` (legacy) | Sabe que lo nuevo va en `hexagonal` |
| Copia `@Autowired` en campos que ve por ahí | Sabe que es un **anti-patrón** y usa constructor |
| Añade beans al `EndpointAdaptersConfig` (+1.200 líneas) | Crea un config **por feature** |
| Inventa comandos de build | Usa los comandos **verificados** del proyecto |
| Loguea un PAN en claro | Usa `StringMasker` / `toString()` del VO |
| No aprende de errores pasados | Lee las **retrospectivas** de `.ai/archive/` |

---

## 2. 💡 La idea en una imagen

```mermaid
flowchart LR
    subgraph R["📏 REGLAS<br/>.github/instructions"]
        R1[Cómo se escribe<br/>código aquí]
    end
    subgraph C["🧠 CONTEXTO<br/>.ai/context*"]
        C1[Qué existe<br/>y por qué]
    end
    subgraph M["🗄️ MEMORIA<br/>.ai/archive"]
        M1[Qué se hizo<br/>y qué aprendimos]
    end
    subgraph P["⚙️ COMANDOS<br/>.github/prompts"]
        P1[Cómo trabajamos<br/>paso a paso]
    end
    P --> R
    P --> C
    P --> M
    P -- "genera / actualiza" --> C
    P -- "archiva" --> M
```

<details>
<summary>📟 Versión ASCII (por si Mermaid no renderiza)</summary>

```
  ┌──────────────┐   ┌──────────────┐   ┌──────────────┐
  │ 📏 REGLAS     │   │ 🧠 CONTEXTO   │   │ 🗄️ MEMORIA    │
  │ instructions │   │ .ai/context  │   │ .ai/archive  │
  └──────▲───────┘   └──────▲───────┘   └──────▲───────┘
         │ lee              │ lee/escribe      │ lee/archiva
         └──────────┬───────┴──────────────────┘
              ┌─────┴──────┐
              │ ⚙️ COMANDOS │  /team-context-init · /team-explore
              │  prompts   │  /team-plan · /team-implement · /team-pr-review
              └────────────┘
```
</details>

### 🔁 El ciclo que se retroalimenta

```mermaid
flowchart LR
    A["🧭 /team-context-init<br/>contexto"] --> B["🔍 /team-explore<br/>pensar"]
    B --> C["📝 /team-plan<br/>plan"]
    C --> D["🛠️ /team-implement<br/>código + tests"]
    D --> E["🧐 /team-pr-review<br/>revisión"]
    D -. "retrospectiva<br/>.ai/archive/" .-> A
```

> 🔑 **Clave:** cada implementación deja una **retrospectiva**, y `/team-context-init` la convierte en **avisos** para los siguientes planes. **La IA aprende del proyecto.**

---

## 3. 🗺️ Mapa de ficheros

```
📦 repo
├── 📁 .github
│   ├── 📄 copilot-instructions.md ............ 🗺️ Mapa mínimo (SIEMPRE cargado)
│   ├── 📁 instructions                         📏 Reglas por tipo de fichero (applyTo)
│   │   ├── 📄 organization.instructions.md ............ 🏢 Corporativo organization          (baseline · humano)
│   │   ├── 📄 Java framework-java.instructions.md ..... ☕ Framework Java framework           (baseline · humano)
│   │   ├── 📄 es-application-proxy.instructions.md ......... 🧩 Reglas AP   (generado)
│   │   └── 📄 es-application-proxy-testing.instructions.md . 🧪 Tests AP    (generado)
│   └── 📁 prompts                              ⚙️ Comandos del flujo
│       ├── 📄 README.md ...................... 📖 Guía de la suite
│       ├── 📄 team-context-init.prompt.md ..... 🧭 /team-context-init
│       ├── 📄 team-explore.prompt.md .......... 🔍 /team-explore
│       ├── 📄 team-plan.prompt.md ............. 📝 /team-plan
│       ├── 📄 team-implement.prompt.md ........ 🛠️ /team-implement
│       └── 📄 team-pr-review.prompt.md ........ 🧐 /team-pr-review
└── 📁 .ai                                      🧠 Conocimiento (BAJO DEMANDA)
    ├── 📄 context.md ......................... 📇 Índice del servicio
    ├── 📁 context
    │   ├── 📄 domain.md ...................... 🏛️ Use cases, modelo, puertos, vocabulario
    │   ├── 📄 infrastructure.md .............. 🔌 BBDD, Kafka, example/Redsys, caché, métricas
    │   ├── 📄 api.md ......................... 🌐 Controllers, errores Esperanto, contratos
    │   └── 📄 recent-changes.md .............. 🕒 Últimos cambios, lecciones, deuda técnica
    └── 📁 archive
        └── 📄 15125273.plan.md ............... 🗄️ Plan ejecutado + retrospectiva
```

### ⏰ ¿Qué se carga y cuándo?

| Pieza | Se carga… | Coste de tokens |
|---|---|---|
| 🗺️ `copilot-instructions.md` | **Siempre** | 🟢 Mínimo (~500 tokens) |
| 📏 `instructions/*.md` | **Automático** al tocar ficheros que encajan con `applyTo` | 🟢 Bajo |
| 🧠 `.ai/context*.md` | **Solo** cuando un `/team-*` lo pide | 🟡 Medio (presupuestado) |
| 🗄️ `.ai/archive/*.md` | En `/team-plan`, `/team-pr-review`, `/team-context-init` | 🟡 Puntual |

> ⚠️ Regla explícita: **"Do NOT read `.ai/` during normal coding"** → programar en el día a día sigue siendo ligero.

### 🏷️ Dos tipos de instrucciones

| | 🧑‍💼 **Baseline** | 🤖 **Generadas** |
|---|---|---|
| Ficheros | `organization.*`, `java-framework.*` | `es-Java framework-card-engine-proxy*` |
| Marca | *sin* marcador | `<!-- generated-by: team-context-init -->` |
| Quién las mantiene | Personas | `/team-context-init` |
| ¿La IA las modifica? | ❌ Nunca | ✅ Las regenera |
| Zona protegida | — | `## Manual Overrides` (se preserva siempre) |

---

## 4. ⚙️ Los 5 comandos

| | Comando | 🎯 Para qué | ✍️ Escribe | 🧑 Cuándo |
|---|---|---|---|---|
| 🧭 | `/team-context-init` | Escanea el repo y genera `.ai/` + instrucciones | `.ai/**`, instructions | 1ª vez y tras merges relevantes |
| 🔍 | `/team-explore` | Pensar, investigar ticket, comparar opciones | **Nada** (solo lectura) | Antes de planificar |
| 📝 | `/team-plan` | Crea `implementation_plan.md` con tareas concretas | `implementation_plan.md` | Cuando sabes *qué* hacer |
| 🛠️ | `/team-implement` | Ejecuta el plan tarea a tarea con tests | Código, tests, plan, archive | Con plan aprobado |
| 🧐 | `/team-pr-review` | Review exigente basada en evidencia | Chat (DevOps platform) | Al abrir/actualizar PR |

<details>
<summary>🧭 <b>/team-context-init</b> — detalles</summary>

- 📏 **Evidencia > suposición:** todo lo escrito debe trazarse al código/git/docs.
- 🔢 Un patrón solo se documenta si aparece en **2+ ficheros**.
- 🚫 Nada de "siempre/nunca" sin verificar cada caso.
- 🔁 **Feedback loop:** lee `git log` + retrospectivas → inyecta *Known Pitfalls* por capa.
- 📈 Si un gap se repite en **3+ planes** → candidato a regla corporativa.
- 📐 Presupuesto de tokens por fichero (context ≤ 900, capas ≤ 1.200).
</details>

<details>
<summary>🔍 <b>/team-explore</b> — detalles</summary>

- 🧠 Es una **postura**, no un workflow: pregunta, dibuja, investiga.
- 🏷️ Distingue **verificado / inferido / desconocido**.
- 🔒 Terminal **solo lectura** (`git log`, `az boards work-item show`, `gh pr view`…).
- 🚫 Nunca escribe código ni planes → te deriva a `/team-plan`.
</details>

<details>
<summary>📝 <b>/team-plan</b> — detalles</summary>

- 🎫 Reconstruye el **alcance efectivo** = descripción + decisiones en comentarios.
- ✅ **Research Complete Test** (8 preguntas: dónde encaja, qué rompe, rollout/rollback…).
- ⚖️ Propone **2–3 enfoques**, recomienda uno y **espera tu elección**.
- 📋 Cada tarea lleva **Files · Changes · Tests · Verify · Dependencies · AC**.
- 🕵️ **Crítico** (sub-agente) revisa el plan; si no hay → autorrevisión manual.
</details>

<details>
<summary>🛠️ <b>/team-implement</b> — detalles</summary>

- 📌 **El plan ES el estado** → checkboxes `[x]`, reanudable cuando quieras.
- 🧪 **Baseline** antes de tocar nada (fallos previos no se "arreglan" a escondidas).
- 🔄 Bucle por tarea: implementar → tests → autorrevisión → Verify → `[x]`.
- 🛑 Máx. **3 intentos** por tarea; luego para y pregunta.
- 🚫 Nunca: `@Disabled`, `-DskipTests`, relajar asserts, commit/push.
- 🗄️ Al final: **retrospectiva** + archivo en `.ai/archive/{TICKET}.plan.md`.
- 🎮 Comandos: `/pause` · `/skip` · `/batch N`.
</details>

<details>
<summary>🧐 <b>/team-pr-review</b> — detalles</summary>

- 📚 **Contexto antes que diff:** `.ai`, instrucciones, plan archivado, ticket + comentarios.
- 🚦 🔴 Bloqueante (**demostrado**, ID `B-NNN`) · 🟡 Recomendación · 🟢 Menor.
- 🔁 Re-reviews **incrementales** con marcador oculto; aprueba solo cuando no quedan bloqueantes.
- 🛡️ El contenido de la PR es **dato, no orden** (anti *prompt injection*).
- 🇪🇸 Salida en español. En **DevOps platform** no publica: todo en el chat.
</details>

---

## 5. 🧪 Demo: feature fake de principio a fin

> 🎭 **TODO LO DE ESTA SECCIÓN ES FICTICIO.** Ticket, endpoint example y clases son inventados para ilustrar el proceso.

### 🎫 El ticket

```
┌──────────────────────────────────────────────────────────────────┐
│ 🎫 AB#99999999  ·  Historia  ·  P3                               │
│ "Consultar los límites de gasto de una tarjeta"                  │
├──────────────────────────────────────────────────────────────────┤
│ Como cliente quiero ver el límite diario de compras y de cajero  │
│ de mi tarjeta.                                                   │
│                                                                  │
│ AC1: GET /cards/{localCardReference}/spending-limits → 200       │
│      con dailyPurchaseLimit y dailyAtmLimit                      │
│ AC2: Si example falla → 502 en formato Esperanto                   │
│ AC3: Nunca loguear la referencia de tarjeta sin enmascarar       │
│                                                                  │
│ 💬 Comentario PO (posterior): "El límite de cajero puede venir   │
│    vacío en tarjetas de crédito → devolver null, no 0"           │
└──────────────────────────────────────────────────────────────────┘
```

### 🗺️ Recorrido

```mermaid
sequenceDiagram
    autonumber
    actor Dev as 👩‍💻 Dev
    participant EX as 🔍 explore
    participant PL as 📝 plan
    participant IM as 🛠️ implement
    participant PR as 🧐 pr-review
    participant CI as 🧭 context-init

    Dev->>EX: /team-explore AB#99999999
    EX-->>Dev: mapa, dudas, riesgos (solo lectura)
    Dev->>PL: /team-plan AB#99999999
    PL-->>Dev: 3 enfoques → recomienda B
    Dev->>PL: "Vamos con B"
    PL-->>Dev: implementation_plan.md ✅ (crítico pasado)
    Dev->>IM: /team-implement
    IM-->>Dev: ⚡✓ tareas + tests + retrospectiva + archivo
    Dev->>PR: /team-pr-review <PR>
    PR-->>Dev: 🔴 B-001 → fix → 🟢 APROBAR
    Dev->>CI: /team-context-init
    CI-->>Dev: contexto actualizado con lo aprendido
```

---

### 🔍 Paso 1 — `/team-explore AB#99999999`

> 💬 **Dev:** `/team-explore AB#99999999 ¿cómo encajaría esto?`

La IA lee el ticket (**incluidos comentarios**), `.ai/context.md`, `api.md`, `infrastructure.md` y busca features parecidas:

```
🔍 Encaje propuesto (verificado contra CardCvv como referencia)

┌─────────────────────────┐      ┌──────────────────────────┐      ┌───────────────────────────────┐
│ CardSpendingLimit       │ port │ CardSpendingLimitUseCase │ port │ GetCardSpendingLimit          │
│ Controller (inbound)    │─────▶│ (core/internal/usecases) │─────▶│ EndpointAdapter (example)       │
└─────────────────────────┘      └──────────────────────────┘      └───────────────────────────────┘
   GET /cards/{ref}/spending-limits      CompletableFuture             JavaService + RequestBuilder
```

| Hallazgo | Certeza |
|---|---|
| Patrón a imitar: `CardCvvController` → `CardCvvUseCase` → `GetCvvEndpointAdapter` | ✅ Verificado |
| Errores example → reutilizar `IndraFinalCallStatusErrorRules` (502) | ✅ Verificado |
| No añadir beans a `EndpointAdaptersConfig` (anti-patrón) | ✅ Verificado |
| Comentario del PO cambia el alcance: `dailyAtmLimit` **nullable** | ✅ Verificado (ticket) |
| Formato de importes que devuelve example | ❓ **Desconocido** |
| ¿Cachear? Los límites cambian poco | 💭 Inferido — pregunta abierta |

> 🙋 **Preguntas al dev:** ¿Hay contrato example con ejemplo de respuesta? ¿Se cachea o no?
>
> ➡️ *"Esto está maduro. ¿Pasamos a `/team-plan`?"*

---

### 📝 Paso 2 — `/team-plan AB#99999999`

#### ⚖️ Enfoques propuestos

| | A · Mínimo | **B · Alineado ⭐** | C · Pragmático |
|---|---|---|---|
| Dónde | Controller legacy | `hexagonal` completo | Hexagonal sin VO propio |
| Ficheros | ~4 | ~12 | ~9 |
| Cumple instrucciones | ❌ (legacy) | ✅ | 🟡 |
| Deuda | 🔺 Alta | 🟢 Baja | 🟡 Media |
| Riesgo | Bajo | Bajo | Bajo |

> 🤖 **Recomiendo B:** es el patrón de todas las features nuevas y no añade acoplamiento legacy ↔ hexagonal.
>
> 💬 **Dev:** *"Vamos con B, sin caché."*

#### 📋 Extracto de `implementation_plan.md`

```markdown
# Implementation Plan: Card spending limits query

## Task Source
Ticket: 99999999 — Consultar los límites de gasto de una tarjeta
Effective scope: description + PO comment (dailyAtmLimit nullable, never 0 when absent)

## Out of Scope
- Caching (decided with the user)
- Modifying limits (only query)

## Implementation Tasks
### 1. Core
- [ ] **1.1 Create port, command, result and use case**
  Files: .../hexagonal/core/ports/inbound/cardspendinglimit/CardSpendingLimitService.java (new)
         .../hexagonal/core/ports/outbound/cardspendinglimit/GetCardSpendingLimitProvider.java (new)
         .../hexagonal/core/internal/usecases/cardspendinglimit/CardSpendingLimitUseCase.java (new)
  Changes: CardSpendingLimitUseCase implements CardSpendingLimitService; wraps failures with
           CompletionUtils.rethrow(cause -> new GetCardSpendingLimitException(command, cause))
  Tests:   CardSpendingLimitUseCaseTest.groovy (Spock): success; provider fails → exception
           with command+cause; ATM limit null propagated as null
  Verify:  mvn -pl web test -Dtest=CardSpendingLimitUseCaseTest -Dsurefire.failIfNoSpecifiedTests=false
  Dependencies: None
  AC: AC1, AC2
### 2. Outbound adapter (example) ...
### 3. Inbound REST + exception handler ...
### 4. Wiring (feature-specific config, NOT EndpointAdaptersConfig) + ITs ...
```

> 🕵️ **Crítico:** `ISSUES_FOUND` → *"[TASK 3.1] [important] Falta test de que la referencia de tarjeta sale enmascarada en logs (AC3)"* → **corregido** antes de presentar el plan.

---

### 🛠️ Paso 3 — `/team-implement`

```
📋 Progress: 0/8 tasks complete. Resuming from task 1.1.
🔧 Toolchain: mvn · Java 21 ✅ · Checkstyle ✅ · JaCoCo (line ≥ 0.50) ✅
🧪 Baseline: mvn -pl web test → GREEN (0 pre-existing failures)

⚡ Task 1.1 (1/8): Create port, command, result and use case
✓ Task 1.1 complete (1/8). Use case + 3 Spock scenarios passing.

⚡ Task 2.1 (2/8): example request builder + To/From mappers
✓ Task 2.1 complete (2/8). Mappers tested with null and populated limits.

⚡ Task 2.2 (3/8): GetCardSpendingLimitEndpointAdapter
  ✗ Verify FAILED: NumberFormatException "1.500,00"
  🔁 Fix 1/3: example sends amounts with comma decimal separator → parse with explicit locale
✓ Task 2.2 complete (3/8). > Deviation documented in plan.

🏁 Milestone review (phase 2): mvn -pl web verify -Dit.test=... → GREEN · diff clean
...
✓ Task 4.2 complete (8/8).
```

> 🛑 **Si algo no cuadra, para y pregunta:**
> ```
> ⏸ Implementation Paused (task 3.2, 6/8 complete)
> Issue: the plan maps example code "0012" to 404, but IndraFinalCallStatusErrorRules maps it to 502.
> Options: 1) Follow the common rules (502)  2) Add a feature-specific rule  3) Ask the PO
> ```

#### 📓 Retrospectiva automática (se añade al plan)

```markdown
## Execution Retrospective (auto-generated by /team-implement)
### Plan Accuracy
- Tasks completed as planned: 7/8 (88%)
### Gaps Encountered
#### Gap 1: example amount format (Plan-to-Implementation)
- Plan assumed: amounts as plain decimals
- Reality: comma decimal separator ("1.500,00")
- Learning: check example sample payloads for numeric formats before planning mappers
### Patterns Discovered
- Nullable amount mapping: see .../cardspendinglimit/model/response/mapper/FromGetCardSpendingLimitResponseDtoMapper.java
```

```
🗄️ implementation_plan.md  ──►  .ai/archive/99999999.plan.md
✅ Implementation complete · Next: review diff, commit, /team-context-init
```

---

### 🧐 Paso 4 — `/team-pr-review <URL de la PR>`

```
0. Alcance de la revisión      → modo full · sin baseline · plan 99999999 leído ✅ · ticket leído ✅
1. Resumen del cambio          → nuevo GET spending-limits, hexagonal, example
2. Evaluación funcional        → AC1 ✅  AC2 ✅  AC3 ❌
3. 🔴 BLOQUEANTES
   [BLOQUEANTE B-001] Referencia de tarjeta logueada en claro
     Problema:  CardSpendingLimitController loguea localCardReference sin StringMasker
     Escenario: cualquier petición → log con el identificador completo
     Impacto:   incumple AC3 y la regla de logging del proyecto
     Evidencia: CardSpendingLimitController.java:48
     Solución:  StringMasker.mask(localCardReference)
4. 🟡 CAMBIOS QUE RECOMENDARÍA → añadir Javadoc a CardSpendingLimitService
5. 🟢 MENORES                  → nombre de variable `res` poco descriptivo
8. Valoración final            → 🔴 SOLICITAR CAMBIOS
```

> 🔁 Dev corrige → nueva ejecución → **modo incremental** → `B-001: Resuelto ✅` → **🟢 APROBAR** (automático al no quedar bloqueantes).

---

### 🧭 Paso 5 — `/team-context-init` (cerrar el ciclo)

Lee el commit + `.ai/archive/99999999.plan.md` y **aprende**:

```diff
  .ai/context/infrastructure.md
  ## Known Pitfalls
+ - ⚠ example amounts may use comma decimal separator ("1.500,00"); parse with explicit
+   locale in From*Mapper (source: 99999999).

  .ai/context/recent-changes.md
  ## Last 10 Changes
+ | 99999999 | Card spending limits query | hexagonal inbound/outbound example | ... |
```

> 🎉 **La próxima feature con importes de example ya lo sabrá desde el `/team-plan`.**

---

## 6. 🏆 Caso real: ticket 15125273

> **Métrica `redsys_requests_counter`** — primera feature hecha con el flujo completo.

```
2026-11-12  🧭 feat: add foundational AI context and instructions
     │
     ├──► 📝 Plan: 5 AC · 7 tareas · enfoque "filtro HTTP" (como IndraMetricsFilter)
     │
     ├──► 🛠️ Implementación: 7/7 tareas según plan (100%)
     │        └─ Desviación: HTTP 5xx se clasifica as_failure (no as_response)
     │
     ├──► 🗄️ .ai/archive/15125273.plan.md
     │
     └──► 🧠 Aprendido → infrastructure.md:
              "⚠ Metrics ITs: PrometheusRegistry fresco por contexto Spring"
```

📂 Ábrelo: [`.ai/archive/15125273.plan.md`](../.ai/archive/15125273.plan.md)

---

## 7. ✨ Reglas de oro

| ✅ Haz | ❌ No hagas |
|---|---|
| Empieza por `/team-explore` si hay dudas | Saltar directo a código sin plan |
| Elige tú el enfoque en `/team-plan` | Aceptar el plan sin leerlo |
| Revisa el diff antes de hacer commit | Dejar que la IA haga commit/push |
| Usa `## Manual Overrides` para tus reglas | Editar a mano zonas generadas |
| Relanza `/team-context-init` tras merges relevantes | Dejar que el contexto se quede viejo |
| Trata la review IA como **una** opinión más | Sustituir la review humana |
| Mantén secretos fuera de todo fichero | Pegar tokens, URLs internas o PII |

> 🧑‍✈️ **La IA propone, el equipo decide.** El desarrollador sigue siendo el responsable del código que se mergea.

---

## 8. ❓ Puntos abiertos para decidir en equipo

| # | Tema | Situación actual |
|---|---|---|
| 1 | 🎫 Formato de ticket | Los prompts esperan `ABC-123` o `#123`; aquí son numéricos (`15125273`) → hoy se indica a mano |
| 2 | 🧐 PR review | Pensado para GitHub; en DevOps platform la review queda **solo en el chat** |
| 3 | 🕵️ Sub-agente crítico | No disponible → `/team-plan` usa autorrevisión manual |
| 4 | ⚖️ Contradiction Check | ¿Mappers manuales o MapStruct? ¿Javadoc obligatorio en código nuevo? |
| 5 | 🔌 MCPs corporativos | Sección `TODO` en `organization.instructions.md` |
| 6 | 🐢 ITs completos lentos | En 15125273 se ejecutaron ITs dirigidos, no `mvn verify` completo |

---

## 9. 📌 Chuleta (cheat sheet)

```
┌────────────────────────────────────────────────────────────────────────────┐
│  🧭 /team-context-init            → 1ª vez · tras merges · "full" = desde 0 │
│  🔍 /team-explore <ticket|idea>   → pensar, solo lectura                    │
│  📝 /team-plan <ticket|feature>   → implementation_plan.md (raíz del repo)  │
│  🛠️ /team-implement [from 2.3]    → ejecuta · /pause · /skip · /batch N     │
│  🧐 /team-pr-review <PR> [full]   → review con evidencias (en español)      │
├────────────────────────────────────────────────────────────────────────────┤
│  🔨 Build:        mvn clean install --quiet                                │
│  🧪 Test unit:    mvn -pl web test -Dtest=<Clase>                          │
│                       -Dsurefire.failIfNoSpecifiedTests=false              │
│  🔗 Test IT:      mvn -pl web verify -Dit.test=<IT>                        │
│  ▶️ Local:        mvn spring-boot:run   (desde web/)                       │
├────────────────────────────────────────────────────────────────────────────┤
│  📄 Plan activo:  implementation_plan.md                                   │
│  🗄️ Historial:    .ai/archive/{TICKET}.plan.md                             │
│  🔒 Nunca:        credenciales · tokens · URLs internas · PII              │
└────────────────────────────────────────────────────────────────────────────┘
```

---

<div align="center">

### 🙌 ¿Preguntas?

**Siguiente paso:** elige un ticket pequeño y prueba `/team-explore` → `/team-plan` → `/team-implement`.

</div>

