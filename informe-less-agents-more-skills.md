# Informe: "Less agents, more skills" aplicado a Harness Grill

**Fecha:** 2026-12-15 · **Versión analizada:** v0.2.1 (`main` @ `ffb271d`)
**Fuente:** *Anthropic's Engineers Stopped Building AI Agents (Here's What They Build Instead)*, Jay E / RoboNuggets, 16:34, publicado el 2026-11-23 — https://www.youtube.com/watch?v=IMSYKloMFrE

> **Estado (2026-12-30):** documento histórico. Las seis fases se publicaron en la v0.3.0; lo que vino después está en [CHANGELOG.md](./CHANGELOG.md).

> **Cómo se analizó el video:** se trabajó solo con el audio. Los minutos 00:00–06:45 se transcribieron en local con WhisperX, en inglés. Los minutos 06:35–16:34 se leyeron de la traducción automática de los subtítulos de YouTube. No se extrajeron fotogramas, así que cualquier gráfico del video se describe según lo que dice el narrador.

---

## 1. Resumen ejecutivo

El video sostiene que la mejor forma de sacar partido a la IA agéntica es usar **un solo agente general y potente, cargado de buenas skills**, y no una flota de agentes especializados. La experiencia de cada dominio va en skills (carpetas con un `SKILL.md`), no en agentes nuevos.

Harness Grill ya acierta en varias cosas: **es una skill**, se distribuye con el estándar abierto (`npx skills add`), usa una entrevista estilo `grill-me` (el propio video cita esa skill como ejemplo) y lleva scripts deterministas dentro de la skill. Sin embargo, **su diseño central va en contra de la tesis del video**. Lo que el usuario elige en la Fase 2 es una **topología de 3, 4 o 6 roles = agentes**. El preset de 6 roles genera **5 subagentes por cada CLI** (10 archivos de agente solo para Claude Code y Codex), y en la práctica cada especialista (`frontend-ui`, `backend-db`, `ai-integrations`, `qa-browser`) es "experiencia de dominio", que es justo lo que el video dice que debe ser una skill.

**Recomendación:** lanzar una **v0.3.0 "Less agents, more skills"** con esta topología por defecto: **1 agente principal + 1 subagente revisor de solo lectura + N skills del proyecto**. Los especialistas pasan a ser skills, se eliminan las instrucciones duplicadas que estorban al modelo y se añade un ciclo de vida para las skills (crearlas trabajando, mejorarlas con las correcciones y medir si aportan).

---

## 2. Qué dice el video (ideas clave)

| # | Idea | Minuto |
|---|---|---|
| 1 | **Analogía:** el modelo es el chip, el agente (harness) es el sistema operativo y las skills son las apps. Para que el equipo haga algo nuevo no compras otro computador, instalas una app. | 00:13 |
| 2 | Los ingenieros de Anthropic dejaron de crear un agente por tarea: el agente de base es **más universal de lo que se creía**, y lo que suele faltar es **tu experiencia**, que es lo que aportan las skills. | 01:20 |
| 3 | **Cuantos menos agentes, mejor:** es más fácil dirigir un equipo pequeño de personas excelentes que 100 empleados digitales, sobre todo si les faltan habilidades. | 01:45 |
| 4 | Una skill es **una carpeta con `SKILL.md`**. El `name` y la `description` son lo más importante: son la "etiqueta de la caja de herramientas" que el modelo compara con la petición para decidir si la abre. Puede incluir ejemplos, plantillas y software propio. | 02:10 |
| 5 | Hay tres capas: **modelo → harness** (prompts de sistema + `CLAUDE.md` + memoria) **→ skills**. "Pocos agentes" significa **pocos espacios de trabajo, cada uno con su propio `CLAUDE.md` y memoria**: un solo espacio y un agente al que se le cargan muchas skills (*"skill max it"*). | 03:01 |
| 6 | Las skills ya son un **estándar abierto** (más de 70 plataformas: Codex, Cursor, Copilot…). Una buena skill sigue sirviendo aunque cambies de proveedor. | 04:37 |
| 7 | Las skills empezaron como procedimientos paso a paso (SOP) y hoy son mucho más. | 05:10 |
| 8 | **Nivel 0** — escribir la skill a mano: no se recomienda. | 05:31 |
| 9 | **Nivel 1** — `skill-creator`: dejar que el modelo cree las skills siguiendo las buenas prácticas de Anthropic, siempre por defecto. | 05:43 |
| 10 | **Nivel 2 — "Skillify":** hacer la tarea una vez con el modelo, corregirlo como a un aprendiz y al final pedirle que **convierta la sesión en una skill**. Cada vez que se repite la tarea con casos nuevos, la skill se afina. Es el método recomendado. | 06:51 |
| 11 | **Nivel 3** — grabar la pantalla narrando la tarea y que el modelo proponga la skill (sirve para tareas visuales o portales sin MCP). | 09:11 |
| 12 | **Nivel 4 — más allá de los pasos:** tipos de skill que no son listas de pasos: **de base de datos** (atajos a tus datos, por ejemplo clientes), **de artefactos** (sistema de diseño: colores, fuentes, plantillas), **de definición** (qué significa una palabra, de una línea, como `grill-me`). Una skill puede ser tan grande como una biblioteca o tan corta como una frase. | 10:21 |
| 13 | **Nivel 5 — skills prestadas:** catálogo de Anthropic, partners y `skills.sh` (Vercel, ordenado por instalaciones). Pedir al agente que **revise la seguridad antes de instalar** y luego **adaptarlas** a tu configuración. | 12:26 |
| 14 | **Nivel 6 — modelos más capaces:** Boris Cherny propone probar cada ~6 meses **sin** `CLAUDE.md`, skills ni hooks. Las instrucciones detalladas que se acumulan pueden **limitar** a modelos como Opus 5.5 ("**hobbling**": el modelo puede hacerlo, pero tú le estorbas). Recomienda comparar una ejecución con skill y otra sin ella. El equipo de Claude Code **recortó un 80 % su prompt de sistema**. | 13:33 |
| 15 | **Conclusión:** son mejores **pocos agentes con skills excelentes** que cientos de agentes que hay que dirigir. | 15:48 |

---

## 3. Diagnóstico de Harness Grill frente al video

### 3.1 Lo que ya está alineado (mantener)

| Práctica del video | Evidencia en el repo |
|---|---|
| Las skills como formato portable y estándar abierto (idea 6) | `skills/harness-grill/SKILL.md`, instalable con `npx skills add mauricloudz/harness-grill`; funciona en Antigravity, Claude Code, Codex, Cursor y Gemini |
| Una skill puede llevar software propio (ideas 4 y 12) | `scripts/harness.py` (2.118 líneas, sin dependencias), los hooks y `validate-verdict` |
| Skills de definición / `grill-me` (idea 12) | La entrevista de una pregunta a la vez ya es la base de la Fase 1 |
| Un solo espacio de trabajo y una sola fuente de verdad (idea 5) | `AGENTS.md` + `.harness/` como SSOT; los adaptadores se generan |
| Revisar la seguridad de las skills de terceros (idea 13) | `guard-pretool` bloquea `curl\|sh`, secretos y comandos destructivos |
| Algunas skills del proyecto ya existen | `task-execution`, `senior-review`, `session-handoff` |

### 3.2 Brechas (ordenadas por impacto)

**B1 — El eje del diseño son los agentes, no las skills (impacto alto).**
La Fase 2 pregunta primero por la *topología de roles*, y `references/topologies.md` define equipos de 3, 4 y 6 agentes. Al ejecutar el bootstrap de 6 roles en una carpeta de prueba se generaron `.claude/agents/` y `.codex/agents/` con **5 agentes cada uno**, frente a solo **3 skills** del proyecto. Los roles `frontend-ui`, `backend-db`, `ai-integrations` y `qa-browser` solo se distinguen por **experiencia y alcance de archivos**, no por necesitar un contexto o permisos aislados. Según el video, deberían ser skills que cargue un único agente.

**B2 — El orquestador es un "agente gestor" (impacto alto).**
`01-orchestrator.md` delega en subagentes y luego fusiona su trabajo. Esa es la "gestión de 100 empleados digitales" que el video desaconseja: cada traspaso pierde contexto y suma coste y puntos de fallo. El agente principal debería **ejecutar** la tarea usando skills, no repartirla.

**B3 — Instrucciones duplicadas y demasiado detalladas, el "hobbling" (impacto alto).**
La regla de "una pregunta a la vez con la opción `(Recommended)` primero" aparece **15 veces** en `.md`/`.tmpl` (SKILL.md, AGENTS.md, orquestador, task-execution, senior-review, AUTONOMY…). Esto contradice el propio principio de fuente única del proyecto, ocupa contexto y es justo el tipo de SOP acumulado que, según el video, frena a los modelos actuales. Un harness de 6 roles recién generado ya suma **~5.100 palabras** de Markdown, TOML y JSON antes de escribir la primera línea de código.

**B4 — Las skills del proyecto quizá no se ven en Claude Code (impacto alto, a verificar).**
Las skills se escriben en `.agents/skills/`, y `references/tool-adapters.md` da por hecho que Claude Code las lee ahí. Claude Code busca las skills del proyecto en `.claude/skills/`. Si no las encuentra, en Claude Code solo funcionan los subagentes, lo que empuja aún más hacia el diseño multiagente. Hay que comprobarlo y, si se confirma, generar también `.claude/skills/` (copia o enlace).

**B5 — No hay ciclo de vida para las skills (impacto medio-alto).**
El harness genera las skills una vez y luego solo las actualiza con `upgrade --update-skills` desde las plantillas. Falta el **Nivel 2 (Skillify)**: convertir las correcciones del usuario y los hallazgos P1/P2 repetidos en mejoras de una skill. Hoy esas lecciones van a `PROGRESS.md`, `DECISIONS.md` y `TECH_DEBT.md`, que son notas, no capacidades que se reutilizan.

**B6 — Las descripciones de las skills no dicen cuándo usarlas (impacto medio).**
Las descripciones de las skills del proyecto explican *qué son* ("Protocol for…", "Runbook for…"), pero no *cuándo* usarlas. El video recalca que la `description` es lo que decide si la skill se abre. Además, la descripción de la skill principal es larga y cuenta las tres fases en vez de priorizar las frases que deben activarla.

**B7 — Solo hay skills de procedimiento (impacto medio).**
Las tres skills son SOP. Falta lo del **Nivel 4**: una skill de *conocimiento del proyecto* (dominio, modelo de datos y decisiones, que ya existen en SPEC/DECISIONS), una skill de *definiciones* (P0/P1/P2, "done", escalado) y, en proyectos con interfaz, una skill de *sistema de diseño*.

**B8 — Las skills prestadas se limitan a una (impacto medio).**
La Fase 2 solo ofrece `ponytail`. No propone buscar skills del stack detectado (por ejemplo en `skills.sh`), ni revisarlas con una checklist antes de instalarlas, ni fijar su versión (**Nivel 5**).

**B9 — No se mide si el harness aporta ni hay un plan de "dieta" (impacto medio).**
No existe un modo de comparar con y sin skills, ni un aviso por exceso de instrucciones, ni una revisión cuando sale un modelo nuevo (**Nivel 6**). `doctor` revisa que los archivos estén bien formados, pero no su tamaño ni su vigencia.

### 3.3 Lo que sí debe seguir siendo un subagente

El **Senior Reviewer** es el único rol que justifica un agente aparte, y no por su especialidad sino por **aislamiento**: contexto nuevo (no hereda el sesgo de quien escribió el código), **solo lectura** impuesta por la herramienta y otro modelo o nivel de razonamiento. Es coherente con el video: el problema que describe son los agentes creados por *dominio*, no los que existen por *aislamiento*. Su procedimiento (el protocolo y el esquema del veredicto) ya vive en una skill (`senior-review`), y eso está bien.

---

## 4. Arquitectura propuesta (v0.3.0)

```
Antes (6 roles)                         Después ("Solo + Reviewer")
──────────────────────────              ──────────────────────────────────────
orchestrator (agente)                   Agente principal (sesión del CLI)
 ├─ frontend-ui    (agente)               carga skills según la tarea:
 ├─ backend-db     (agente)                 task-execution · frontend-ui
 ├─ ai-integrations(agente)                 backend-db · ai-integrations
 ├─ qa-browser     (agente)                 e2e-verify · project-knowledge
 └─ senior-reviewer(agente)                 glossary · skillify · session-handoff
                                         └─ senior-reviewer (ÚNICO subagente:
                                            contexto nuevo + solo lectura)
```

- **Topología por defecto:** `solo` (1 agente + revisor). Los presets 3, 4 y 6 quedan como *legacy* y se pueden elegir con un aviso explícito. La paralelización con `git worktree` se mantiene, pero se hace con **varias sesiones del mismo agente**, no con agentes de distinto tipo.
- **Los especialistas pasan a ser skills.** Cada una tiene una descripción con frases de activación ("Use when editing `src/app/`…") y su alcance de archivos se mantiene como guía. Lo que de verdad protege es `guard-pretool`.
- **Los permisos dejan de depender del rol.** El alcance de escritura de cada tarea (`scope_paths` en TASKS.json) ya existe y lo puede aplicar el hook, así que no hace falta un agente distinto para cada alcance.

---

## 5. Plan de trabajo

Está dividido en fases que se pueden publicar por separado, con un PR por fase. Las estimaciones son orientativas (cada "día" es una sesión de trabajo con agente).

### Fase 0 — Verificar la base (½ día)
1. Comprobar dónde busca skills cada CLI (Claude Code `.claude/skills/`, Codex y Antigravity `.agents/skills/`, Gemini y Cursor) y corregir `references/tool-adapters.md`. → **B4**
2. Si se confirma, hacer que `sync-adapters` también escriba `.claude/skills/` y añadir a `smoke-test --self-test` una prueba de que la skill se encuentra.
3. Medir y registrar la línea base: palabras por topología, número de archivos generados y tiempo del bootstrap.

**Criterio de cierre:** las skills del proyecto aparecen en los 3 CLIs principales, con un test que lo comprueba.

### Fase 1 — Topología `solo` y especialistas como skills (2–3 días) → **B1, B2, B3**
1. Crear `project-skills/` para `frontend-ui`, `backend-db`, `ai-integrations` y `e2e-verify` (antes `qa-browser`) a partir del contenido de `roles/02–05`.
2. Pasar el orquestador al bucle principal de `AGENTS.md.tmpl` + `task-execution` y quitar la delegación en subagentes.
3. Añadir `--topology solo` (por defecto) en `harness.py`/`bootstrap`. `sync-adapters` genera **solo** `senior-reviewer` en `.claude/agents/` y `.codex/agents/`.
4. Reescribir la Fase 2 de `SKILL.md`: la primera pregunta pasa a ser *"¿Qué skills de dominio necesita este proyecto?"* (sugeridas a partir del stack detectado) en lugar de "¿cuántos roles?". Mover los presets 3/4/6 a `references/topologies.md` como opción *legacy*.
5. Actualizar `doctor` y `smoke-test` (el invariante del revisor sigue igual).

**Criterio de cierre:** el bootstrap con `solo` genera 1 subagente por CLI y entre 6 y 8 skills; todos los tests pasan en Linux, macOS y Windows.

### Fase 2 — Dieta de instrucciones (1–2 días) → **B3, B6**
1. Dejar la regla de interacción de una pregunta a la vez en **un solo sitio**: una skill de definición corta, `ask-one-question`, o una sección única de `AGENTS.md`, y que el resto la referencie con una línea.
2. Reducir `AGENTS.md.tmpl` a lo imprescindible: invariantes de seguridad, mapa del harness y arranque de sesión. Mover el resto a skills que se cargan cuando hacen falta. **Meta: −50 % de palabras.**
3. Reducir `SKILL.md` principal a menos de 120 líneas y pasar el detalle de cada fase a `references/phase-*.md`.
4. Reescribir todas las `description` con el formato *qué hace + "Use when…" + frases de activación*.
5. Añadir a `doctor` la métrica `instruction_budget`: avisa si el total de palabras siempre cargadas (AGENTS + CLAUDE + descripciones) supera un umbral configurable.

**Criterio de cierre:** el harness de referencia pasa de ~5.100 a ≤2.500 palabras sin perder ninguna prueba de seguridad.

### Fase 3 — Ciclo de vida de las skills (2 días) → **B5, B7**
1. Crear una skill de proyecto **`skillify`** (Nivel 2). Al cerrar una tarea con correcciones del usuario, o cuando un hallazgo P1/P2 se repite, propone *crear o mejorar* una skill concreta con un diff y la aprobación del usuario.
2. Añadir a `session-handoff` un paso de cierre: "¿alguna lección de esta sesión debería ir a una skill?".
3. Hacer que la Fase 1 genere skills de conocimiento (Nivel 4):
   - `project-knowledge` (skill de "base de datos"): enlaces a SPEC, modelo de datos, flujos críticos y DECISIONS.
   - `glossary` (skill de definición): P0/P1/P2, "done", HITL, escalado y términos del dominio.
   - `design-system` (opcional, para proyectos con interfaz).
4. Indicar en el `SKILL.md` principal que las skills nuevas se crean con `skill-creator` cuando el CLI lo tenga (Nivel 1).

**Criterio de cierre:** en un proyecto de prueba, una corrección repetida termina en un cambio de skill aprobado; la Fase 1 genera las 2 o 3 skills de conocimiento.

### Fase 4 — Skills prestadas con revisión (1 día) → **B8**
1. Pregunta en la Fase 2: *"Detecté Next.js + Supabase: ¿quieres buscar skills de la comunidad para este stack?"*, con la búsqueda en `skills.sh` primero.
2. Añadir la checklist `references/skill-vetting.md`: origen e instalaciones, scripts incluidos, red, acceso a secretos y permisos. La revisión se hace **antes** de instalar.
3. Registrar las skills de terceros con su versión o commit fijado en `.harness/skills.lock.json`, y que `doctor` avise si cambian.

### Fase 5 — Medición y "dieta" periódica (1–2 días) → **B9**
1. Añadir `harness.py eval`: un protocolo A/B que ejecuta la misma tarea **con y sin** una skill (o sin el harness) y compara el resultado de `verify.sh`, el veredicto del revisor y el número de iteraciones. Basta con un informe en Markdown.
2. Guardar en `.harness/autonomy.json` (o `harness.json`) el modelo con el que se revisó el harness por última vez. Al cambiar de modelo, `doctor` sugiere una revisión de "dieta" (Nivel 6).
3. Documentar en `references/` la práctica de revisar cada 6 meses o con cada modelo nuevo y retirar las instrucciones que ya no aporten.

### Fase 6 — Migración, documentación y lanzamiento (1 día)
1. `upgrade-harness --migrate-to-skills`: convierte un proyecto de 4 o 6 roles a `solo` sin perder nada (mueve los roles a skills, borra los adaptadores de agentes obsoletos y conserva el revisor). Primero con `--dry-run`.
2. Actualizar README, README.es, la landing en `docs/` y el CHANGELOG (**v0.3.0**, con una nota de *breaking change* en la topología por defecto).
3. Cambiar el mensaje del README de "multi-agent harness" a "one agent, many skills, one independent reviewer".

### Cronograma sugerido

| Semana | Fases | Entregable |
|---|---|---|
| 1 | 0, 1 | Topología `solo` funcionando y skills visibles en Claude Code |
| 2 | 2, 3 | Harness con la mitad de instrucciones; `skillify` y skills de conocimiento |
| 3 | 4, 5, 6 | Skills prestadas con revisión, `eval`, migración y publicación de v0.3.0 |

---

## 6. Riesgos y cómo mitigarlos

| Riesgo | Mitigación |
|---|---|
| Romper proyectos que ya usan 4 o 6 roles | Mantener los presets *legacy*; migración opcional con `--dry-run`; anunciar en el CHANGELOG |
| Perder el control de permisos que daban los agentes por rol | Hacer que `guard-pretool` aplique `scope_paths` de la tarea activa; el revisor sigue en solo lectura |
| Recortar instrucciones y perder seguridad | Los invariantes de seguridad son código (hooks) y no prosa; las pruebas de seguridad de `smoke-test` deben seguir pasando |
| Que las skills no se activen por descripciones mal escritas | Pruebas de activación con `eval` y la plantilla "Use when…" |
| Skills de terceros maliciosas | Revisión antes de instalar, versión fijada y `guard-pretool` en el momento de usarlas |

---

## 7. Próximo paso recomendado

Empezar por la **Fase 0**. Es pequeña, confirma o descarta la brecha más grave (B4) y deja medida la línea base para comprobar después el recorte de la Fase 2.

---

## 8. Resultado de la Fase 0 (2026-12-15)

**B4 confirmada y corregida.** Según la documentación oficial de cada CLI:

| CLI | Ruta de skills del proyecto | ¿Lee `.agents/skills/`? |
|---|---|---|
| Claude Code | `.claude/skills/` | No |
| OpenAI Codex | `.agents/skills/` | Sí (nativa) |
| Google Antigravity | `.agents/skills/` | Sí (nativa) |
| Gemini CLI | `.gemini/skills/` o `.agents/skills/` | Sí (alias) |
| Cursor | Sin verificar (la página de documentación redirige a otro dominio) | — |

`sync-adapters` ahora copia cada skill de `.agents/skills/` a `.claude/skills/`, con un marcador de archivo generado. No pisa skills escritas por el usuario ni enlaces de `npx skills add`, y borra las copias que quedan huérfanas.

**Línea base** (bootstrap con adaptadores antigravity, claude y codex; `ponytail` activado; macOS):

| Topología | Archivos | Archivos de agente | Skills | Palabras de instrucciones (sin scripts) | Palabras siempre cargadas (AGENTS + CLAUDE) | Bootstrap |
|---|---|---|---|---|---|---|
| 3 roles | 37 | 4 | 3 | 4.675 | 523 | 0,2 s |
| 4 roles | 40 | 6 | 3 | 5.101 | 523 | 0,2 s |
| 6 roles | 46 | 10 | 3 | 5.826 | 523 | 0,2 s |

Las palabras totales ya incluyen las copias de las 3 skills en `.claude/skills/` (unas 700 palabras), por eso el dato de 6 roles es mayor que el ~5.100 medido antes del cambio.

---

## 9. Resultado de la Fase 1 (2026-12-15)

`bootstrap` usa ahora `--topology solo` por defecto: el agente principal hace la tarea, el único subagente es `senior-reviewer` y los especialistas son skills que se eligen con `--skills`.

| Configuración | Archivos | Archivos de agente | Skills | Palabras de instrucciones (sin scripts) |
|---|---|---|---|---|
| `solo`, sin skills de dominio | 33 | 2 | 3 | 3.989 |
| `solo`, con las 4 skills de dominio | 41 | 2 | 7 | 5.085 |
| 6 roles (heredada) | 46 | 10 | 3 | 5.859 |

Las palabras incluyen la copia de cada skill en `.claude/skills/`. El recorte de instrucciones es el objetivo de la Fase 2.

Pendiente de fases posteriores: la landing (`docs/index.html`) sigue describiendo las topologías de roles, y los proyectos existentes de 3, 4 o 6 roles no tienen todavía migración automática (Fase 6).

---

## 10. Resultado de la Fase 2 (2026-12-15)

- **Regla de preguntas en un solo sitio:** está definida una vez en `AGENTS.md` (sección *Asking the Human*). Las skills, `AUTONOMY.md` y el rol heredado del orquestador solo la referencian. El self-test falla si alguien la vuelve a duplicar.
- **`SKILL.md` principal:** de 195 a 51 líneas (de 1.848 a 531 palabras). El detalle de cada fase está en `references/phase-1-idea.md`, `phase-2-harness.md` y `phase-3-materialize.md`.
- **Descripciones:** todas las skills dicen cuándo usarse ("Use when…").
- **`doctor`:** nuevo chequeo `instruction_budget`, con límite configurable en `.harness/autonomy.json` (800 palabras por defecto).

| Medida (`solo`, adaptadores antigravity, claude y codex) | Antes de la Fase 2 | Después |
|---|---|---|
| `AGENTS.md` generado | ~590 palabras | 382 (−35 %) |
| Siempre cargado (`AGENTS.md` + descripciones, 7 skills) | — | 646 de 800 |
| Total sin skills de dominio | 3.989 | 3.709 |
| Total con las 4 skills de dominio | 5.085 | 4.805 |
| Total de 6 roles (heredada) | 5.859 | 5.495 |

**Metas no alcanzadas:** el plan pedía −50 % en `AGENTS.md` y un total ≤2.500 palabras. Se logró −35 % y 3.709. Lo que queda es sobre todo contenido que no se carga en cada sesión: las plantillas de SPEC, AUTONOMY y `autonomy.json` (patrones del guard), el revisor generado para dos CLIs y la copia de las skills en `.claude/skills/` (unas 700–1.250 palabras duplicadas).

---

## 11. Resultado de la Fase 3 (2026-12-15)

- **`skillify` (skill base nueva):** convierte las correcciones del usuario y los hallazgos repetidos en un cambio de skill, con diff y aprobación previa. `task-execution` (paso 9) y `session-handoff` (cierre de sesión) remiten a ella.
- **Skills de conocimiento:** todo harness trae `project-knowledge` (índice de SPEC y DECISIONS más hechos duraderos) y `glossary` (P0/P1/P2, "done", HITL y términos del dominio). `design-system` es opcional con `--skills`. Son contenido del proyecto: `upgrade --update-skills` no las sobrescribe, y hay una prueba que lo comprueba.
- **Entrevista:** la Fase 1 propone rellenar estas skills con lo que salió de la entrevista, y la Fase 3 las completa al materializar.
- **Presupuesto:** con las 12 skills posibles, lo siempre cargado queda en 660 de 800 palabras. El chequeo detectó que la primera versión se pasaba (819) y se acortaron todas las descripciones.

**Sin verificar:** el criterio de cierre pedía ver, en un proyecto de prueba, que una corrección repetida termina en un cambio de skill aprobado. Eso requiere una sesión real de un agente con el harness y no se hizo; solo está probado que las skills se generan, se enlazan y no se sobrescriben.

---

## 12. Resultado de la Fase 4 (2026-12-15)

- **Entrevista:** la Fase 2 nombra el stack detectado y pregunta si buscar skills de la comunidad para él, además de `ponytail`.
- **Checklist `references/skill-vetting.md`:** cómo buscar candidatos, qué inspeccionar **antes** de instalar (origen, instrucciones, código incluido, red, secretos, permisos y dependencias), cuándo rechazar, y cómo adaptar y fijar la skill. Instalar una skill de terceros pasa a ser una pausa de aprobación humana en `AUTONOMY.md`.
- **Comando `skill-lock`** (`add`, `verify`, `list`, `remove`): guarda en `.harness/skills.lock.json` el origen, la versión, la fecha y un hash del contenido de cada skill revisada.
- **`doctor`:** nuevo chequeo `third_party_skills`, que avisa si una skill fijada cambió o falta.

**Límites:** el harness no busca ni revisa skills por sí solo; la búsqueda y la revisión las hace el agente siguiendo la checklist. El hash detecta cambios posteriores, pero no demuestra que la skill fuera segura al fijarla.

---

## 13. Resultado de la Fase 5 (2026-12-15)

- **Comando `eval`:** `eval start --skill <nombre|all>` crea dos copias de trabajo de git desde el último commit, una con la skill y otra sin ella. `eval score` compara en ambas el resultado de `verify`, el tamaño del cambio, los commits y, si se le pasan, los veredictos del revisor, y guarda un informe en `.harness/evals/<id>/report.md`. `eval clean` borra las copias.
- **Registro de revisión:** `bootstrap --model` y `mark-reviewed --model` guardan el modelo y la fecha en `.harness/harness.json`.
- **`doctor`:** nuevo chequeo `harness_review`, que avisa si el modelo en uso (`--model` o `HARNESS_MODEL`) es distinto del registrado, o si pasaron más de 180 días desde la última revisión.
- **Guía `references/harness-diet.md`:** cuándo revisar, cómo comparar cada skill y qué nunca se recorta (guard, listas de bloqueo, pausas de aprobación y revisor de solo lectura).

**Límites:** `eval` no ejecuta el agente: prepara las dos carpetas y compara los resultados, pero la tarea hay que lanzarla a mano en cada una. Una sola ejecución por brazo es una señal débil y el informe lo advierte. `doctor` no puede saber por sí solo qué modelo está en uso; hay que indicárselo.

---

## 14. Resultado de la Fase 6 (2026-12-15)

- **Migración:** `upgrade-harness --migrate-to-skills` (con `--dry-run`) convierte un harness de 3, 4 o 6 roles a `solo`. Los especialistas pasan a skills de dominio, los archivos de rol se mueven a `.harness/roles/legacy/`, se actualizan `TASKS.json` y la sección del modelo operativo de `AGENTS.md`, y se borran los adaptadores de subagentes que sobran. No se elimina contenido del usuario ni se sobrescriben skills existentes. Si un rol estaba personalizado, la migración lo avisa para fusionar sus reglas en la skill.
- **Documentación:** la landing (`docs/index.html`) describe ahora el modelo de un agente con skills; los dos README llevan el mensaje "un agente, muchas skills y un revisor independiente" y el comando de migración.
- **CHANGELOG:** la sección pasa a ser **0.3.0** con fecha 2026-12-15.

**Publicación:** al escribir esta sección faltaban el commit, el tag y el CI; la v0.3.0 se publicó después.
