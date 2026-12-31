<div align="center">
  <img src="./assets/logo-paint.png" alt="Logo meme minimalista de Harness Grill: un collar con correa, estrella de IA de 4 puntas y expresión decidida sobre una parrilla a carbón" width="230" />

  <h1>Harness Grill</h1>

  <p><strong>Pon tu idea cruda a la parrilla. Forja un arnés agéntico agnóstico listo para T-001.</strong></p>

  <p>
    <a href="https://github.com/mauricloudz/harness-grill/actions/workflows/ci.yml"><img src="https://github.com/mauricloudz/harness-grill/actions/workflows/ci.yml/badge.svg" alt="Estado CI" /></a>
    <a href="./LICENSE"><img src="https://img.shields.io/badge/license-MIT-blue.svg" alt="Licencia MIT" /></a>
    <a href="https://mauricloudz.github.io/harness-grill/"><img src="https://img.shields.io/badge/docs-GitHub%20Pages-orange.svg" alt="Sitio Web" /></a>
  </p>

  <p>
    <a href="./README.md">English</a> | Español | <a href="https://mauricloudz.github.io/harness-grill/">Sitio Web</a>
  </p>
</div>

---

**Harness Grill** es una meta-skill open-source y portable (`skills/harness-grill/SKILL.md` + plantillas + scripts determinísticos) diseñada para llevar cualquier idea de software —o repositorio existente— a un **arnés agéntico (Agentic Harness)** listo para construir de forma equivalente en **Google Antigravity**, **Claude Code** y **OpenAI Codex**.

> `Agente Confiable = Modelo + Guías Pre-Acción + Sensores Determinísticos Post-Acción + Memoria en Archivos (SSOT)`

Toda la verdad vive una sola vez en `AGENTS.md` y `.harness/`.

**Un agente, muchas skills y un revisor independiente.** En lugar de un equipo de agentes especialistas que hay que coordinar, el harness le da a un solo agente capaz el conocimiento del proyecto como skills que carga cuando las necesita, y mantiene un único Senior Reviewer de solo lectura para una segunda mirada sin sesgo. Los adaptadores delgados para cada herramienta se regeneran de forma determinística con `scripts/harness/sync-adapters.sh`.

---

## Instalación Rápida

```bash
npx skills add mauricloudz/harness-grill
```

Instalación global en todos los agentes detectados:

```bash
npx skills add mauricloudz/harness-grill -g --agent '*'
```

Luego abre tu proyecto en **Antigravity**, **Claude Code** o **Codex** y pide:

> *"Usa la skill `harness-grill` para entrevistar mi idea y dejar listo el arnés agéntico del repositorio."*

La entrevista se adapta automáticamente al idioma en que escribas y avanza **una pregunta a la vez** con opciones de selección múltiple y **`(Recommended)` primero**—usando el selector interactivo nativo de cada CLI (`ask_question` en Antigravity, `AskUserQuestion` en Claude Code, o lista numerada con opción abierta en Codex y CLIs sin widget nativo) tanto en el diseño inicial como en las compuertas HITL del proyecto.

### Actualizar

`upgrade` instala los scripts de la copia que lo ejecuta, así que una copia vieja trae de vuelta scripts viejos. Actualiza primero la skill:

```bash
npx skills update harness-grill
```

Después pide a tu agente: *"usa la skill `harness-grill` para actualizar el arnés de este proyecto"*, o ejecuta tú `upgrade-harness.sh` (ver [Uso Directo por CLI](#uso-directo-por-cli-macos-linux-y-windows)). Una copia hecha a mano se reemplaza a mano.

---

## Las 3 Fases de Harness Grill

1. **Fase 1 — Grill de Idea & Planificación (`grill-me`):** Entrevista secuencial sobre negocio, alcance MVP vs fases futuras, arquitectura/stack, restricciones críticas, tamaño del equipo, presupuesto y jurisdicción, y riesgos; cuestiona los supuestos débiles en lugar de darte la razón. Genera `.harness/SPEC.md` y un backlog atómico `.harness/TASKS.json` y solicita tu aprobación.
2. **Fase 2 — Grill del Arnés Agnóstico:** Elige las **skills de dominio** del proyecto para el modelo por defecto `solo` (**un agente, muchas skills y un revisor independiente**: `frontend-ui`, `backend-db`, `ai-integrations`, `e2e-verify`, y `deploy-verify` para proyectos que se despliegan en un proveedor de nube; los equipos de `3`, `4` o `6` roles quedan como opción heredada), preservando siempre un **Senior Reviewer en contexto fresco, solo lectura y modelo de máximo razonamiento** como único rol de subagente (para una búsqueda amplia, la sesión principal puede usar además un ayudante temporal de búsqueda, de solo lectura), con cada revisión atada a un commit y con alcance y límite de tiempo, integración opcional de [`DietrichGebert/ponytail`](https://github.com/DietrichGebert/ponytail), política `P0/P1/P2` con tope de ciclos antes de escalar, flujo Git y pirámide de QA.
3. **Fase 3 — Auditoría, Declaración de Autonomía & Preparación del Ambiente:** Audita tu entorno local (`git`, runtimes, CLIs), negocia permisos explícitos, hooks `PreToolUse`/`Stop`, denylist de comandos destructivos/secretos y compuertas HITL en `.harness/AUTONOMY.md` + `.harness/autonomy.json`, pregunta si el agente debe iniciar solo el siguiente paquete de tareas (`--task-loop`) y si desarrollar primero en local (`--environments`), pregunta qué rutas deciden qué pasa (`--protect`), qué es lo peor que puede causar un bug (`--review-failure`) y si añadir el workflow de GitHub y los code owners (`--ci github`, `--codeowner`), pregunta qué carpetas nunca se deben versionar (`--never-stage`), el formato de los commits (`--commit-format standard|short`) y el idioma de commits y pull requests (`--deliverable-language`), materializa **SSOT + Thin Adapters**, corre `smoke-test.sh` y deja el repo listo para `T-001`.

---

## Qué Genera en tu Proyecto

| Capa | Archivos | Para qué sirve |
| :--- | :--- | :--- |
| **Fuente única (se edita aquí)** | `AGENTS.md`, `.harness/`, `REVIEW.md` | Especificación, backlog, traspasos, permisos, skills de terceros fijadas y la definición del revisor. `REVIEW.md` contiene las reglas del revisor propias del proyecto y nunca se sobrescribe |
| **Skills del proyecto** | `.agents/skills/<nombre>/SKILL.md` | Ciclo de trabajo (`task-execution`, `senior-review`, `session-handoff`, `skillify`, `verify`), conocimiento (`project-knowledge`, `glossary`, `design-system` y `deploy-verify` opcionales) y dominio (`frontend-ui`, `backend-db`, `ai-integrations`, `e2e-verify`). `verify` indica cómo ejecutar la app de verdad y mostrar evidencia antes de la revisión, con una lista de revisión de interfaz para escritorio y teléfono táctil; `deploy-verify` explica cómo comprobar un despliegue en el sitio en producción. Ambas son propias del proyecto |
| **Adaptadores generados** | `CLAUDE.md`, `.claude/`, `.codex/`, `.agents/hooks.json` (y `.cursor/`, `.gemini/` con `--adapters all`) | Hooks, permisos y el subagente `senior-reviewer` para cada CLI. Claude Code solo lee skills en `.claude/skills/`, así que ahí `sync-adapters.sh` crea enlaces relativos a `.agents/skills/` en macOS y Linux y copias en Windows; los equipos que mezclan sistemas ponen `"skills_mirror": "copy"` en `.harness/autonomy.json`. Los ajustes propios del proyecto para Claude Code van en `.harness/claude-settings.extra.json`, que se fusiona en cada sync |
| **CI y code owners *(opcional)*** | `.github/workflows/harness-verify.yml`, `.github/CODEOWNERS` | `--ci github` ejecuta `verify.sh --full` en cada pull request; `--codeowner @org/equipo` asigna como dueño a quien revisa los archivos que deciden qué pasa. Un archivo existente nunca se modifica |
| **Motor** | `scripts/harness/` | Núcleo en Python 3 sin dependencias, con wrappers `.sh`, `.cmd` y `.ps1` |

Edita solo la fuente única y las skills en `.agents/skills/`; después ejecuta `bash scripts/harness/sync-adapters.sh`. Con enlaces, Claude Code ve al instante la edición de una skill; el sync hace falta para las skills nuevas y para los demás adaptadores.

---

## Mantener el Harness Sano

| Comando (`scripts/harness/`) | Qué hace |
| :--- | :--- |
| `doctor.sh [--strict] [--model <id>]` | Informe de salud (`--strict` también falla con advertencias): archivos de la fuente única, adaptadores desincronizados y revisor en solo lectura. Incluye `instruction_budget` (palabras siempre cargadas frente al límite de `.harness/autonomy.json`, 800 por defecto), `third_party_skills` (las skills fijadas siguen igual que cuando se revisaron), `harness_review` (cambió el modelo, detectado desde el hook Stop en Claude Code y Codex, o pasaron más de 180 días desde la última revisión), `claude_permissions` (reglas allow demasiado amplias como `Bash(*)` o `Bash(git push *)`, y cualquier regla `Write(...)`), `instruction_style` (reglas en mayúsculas enfáticas como `IMPORTANT` o `MUST` fuera de bloques de código) y `runtime_scripts` (falta un wrapper del runtime como `next-task.sh`; ejecuta `upgrade`), además de `context_size` (ver `brief.sh`) y `untracked_caches` (cachés de CLI y salidas de pruebas que aún no están en `.gitignore`) |
| `brief.sh [--target <dir>] [--json]` | Solo lectura. Una pantalla para empezar la sesión: rama, último commit, rutas modificadas, política, el siguiente paquete de tareas, el recuento de deuda abierta y el inicio de `PROGRESS.md`. El mapa de archivos `.harness/INDEX.md` se lee solo cuando hace falta, y el chequeo `context_size` de `doctor` avisa cuando `PROGRESS.md` o `INDEX.md` superan `progress_max_lines` (45) o `index_max_lines` (120) |
| `next-task.sh [--json] [--owner <rol>]` | Solo lectura. Devuelve el siguiente paquete de tareas: sus tareas, la rama sugerida (`branch`), `stack_on` (la rama sobre la que apilar cuando una dependencia sigue en `review`) y si alguna tarea requiere aprobación humana (HITL). `--owner` limita a un `owner_role`. Si nada es elegible, explica por qué; falla con un `TASKS.json` mal formado, una dependencia desconocida o un ciclo |
| `validate-verdict.sh [--append-debt] [--commit <sha>]` | Valida el veredicto JSON del revisor; rechaza un `APPROVE` con un `P2` sin corregir. Con `--commit` (o `commit` en el veredicto), un `APPROVE` termina con código 4 cuando el código cambió después de ese commit. Con `--append-debt`, un `APPROVE` válido registra una sola vez los pendientes que dependen de algo externo bajo `## From reviews` en `.harness/TECH_DEBT.md` |
| `skill-lock.sh scan\|add\|verify\|list\|remove` | `scan --path <dir>` (antes de instalar) o `--name <skill>` lista los archivos ejecutables y las líneas que conviene leer, sin ejecutar nada; no es un veredicto. `add` imprime el mismo informe y fija la skill en `.harness/skills.lock.json` (origen, versión, fecha y hash del contenido); `verify` detecta cambios posteriores |
| `eval.sh start\|score\|clean` | Comparación A/B: crea copias de trabajo de git con y sin una skill, y compara verificación, tamaño del cambio y veredictos del revisor en `.harness/evals/<id>/report.md`. `start --runs N` (de 1 a 10) hace varias ejecuciones por lado, informadas como mediana y rango. El tiempo, los turnos y el costo se agregan cuando guardas la salida JSON de Claude Code. La tarea la lanzas tú con el mismo prompt en todas las carpetas |
| `mark-reviewed.sh [--model <id>]` | Registra el modelo y la fecha de la última revisión del harness en `.harness/harness.json`. `--model` acepta varios ids separados por comas; sin él, se usa el modelo detectado desde el hook Stop |

Las skills crecen con el proyecto: la skill `skillify` convierte tus correcciones y los hallazgos de revisión repetidos en mejoras de una skill, mostrando el diff y pidiendo tu aprobación. `upgrade --update-skills` conserva las lecciones bajo `## Project lessons` y no sobrescribe una skill que el proyecto editó: deja la versión nueva en `.harness/scratch/skill-updates/`. En un proyecto creado antes de la v0.5.0, la primera ejecución no puede distinguir tus ediciones, así que actualiza la skill y guarda ahí el archivo anterior. Dos manuales de la meta-skill cubren el resto: [skill-vetting.md](./skills/harness-grill/references/skill-vetting.md) (revisar skills de terceros antes de instalarlas) y [harness-diet.md](./skills/harness-grill/references/harness-diet.md) (retirar instrucciones que los modelos nuevos ya no necesitan).

---

## Guardas, Autonomía y Verificación

> Actualizado en v0.5.1.

**La guarda falla cerrada.** Los lanzadores `.sh`/`.cmd`/`.ps1` buscan un Python 3 real (se descarta el stub `python3` de la Microsoft Store). `HARNESS_PYTHON` permite elegir uno: una ruta o un comando con argumentos, como `py -3`; si el valor no sirve, se bloquea en vez de elegir otro. Si no hay ninguno, o la guarda termina con un código distinto de 0 o 2, la llamada a la herramienta se bloquea. `check-stop.sh` avisa y termina con 0 sin Python, para que un hook Stop roto no atrape al agente. La guarda también ve a través de `git -C <ruta>` y `git -c k=v`, y revisa los mensajes de commit pasados con `-F <archivo>`, `-F -`, `-m` repetido o un heredoc. Pide aprobación antes de editar los archivos de guardarraíles del harness (`.harness/autonomy.json`, `.harness/claude-settings.extra.json`, `.claude/settings*.json`, `scripts/harness/**`, `REVIEW.md`, `.github/CODEOWNERS`), con herramientas de edición o escrituras de shell, y antes de comandos que descartan trabajo sin commitear: `git checkout -- <ruta>` / `git checkout .`, `git restore`, `git stash drop|clear`, `git clean -f`.

**También revisa lo que se publica.** Con `allow_ai_coauthorship: false`, se deniegan los trailers de coautoría de IA y las líneas «generated with» en mensajes de commit, tag y merge y en los textos de `gh` (pull requests, issues, releases y API), incluidos los archivos de cuerpo y de notas. `git_policy.forbidden_deliverable_terms` lista palabras que no pueden aparecer en esos textos, `git_policy.commit_format: "short"` solo admite mensajes de commit de una línea y `never_stage_paths` impide que `git add` y `git commit` versionen carpetas privadas. Instalar una skill con el instalador `skills` siempre pide aprobación. El límite: la guarda ve los comandos de shell que ejecuta el agente, no los textos enviados con herramientas MCP de GitHub ni por una persona en una terminal.

**Los perfiles de autonomía cambian lo que Claude Code pregunta.** `bootstrap --autonomy <perfil>` escribe `permission_preset` en `.harness/autonomy.json` y `sync` lo traduce a `.claude/settings.json`:

| Perfil | Permitido sin preguntar (Claude Code) | Push a ramas de tarea |
| :--- | :--- | :--- |
| `conservative` | Nada adicional | Pregunta |
| `balanced` | Ediciones en el proyecto, git de solo lectura, `git add/commit/switch/checkout -b/restore --staged/mv`, scripts del harness y los comandos de verificación del stack detectado (tests, lint, typecheck, build) | Permitido |
| `high-local` | `balanced` más `<pm> run *`, `git merge`, `git pull --ff-only`, `git stash push/list` y `gh pr create/edit/ready/view/status/checks/diff` | Permitido |

Todos los perfiles preguntan antes de hacer push a `main`/`master`, tags u otras ramas, `gh pr merge`, comandos de despliegue, instalar dependencias o tocar los archivos de guardarraíles, y deniegan leer o editar `.env*`, `*.pem` y `*.key`. Las ramas de tarea son las que empiezan con `feat/`, `fix/`, `chore/` o `docs/` (`push_task_branches`); `--branch-prefix tarea/` agrega más. Las listas allow existen solo para Claude Code; los demás CLIs reciben la guarda y la política de push. Pon los ajustes propios del proyecto para Claude en `.harness/claude-settings.extra.json`: se fusiona en `.claude/settings.json` en cada `sync`, y las reglas deny/ask y los hooks generados no se pueden quitar. Los proyectos creados antes de estas claves conservan `permission_preset: none` tras `upgrade`, que explica cómo activarlo. Detalles: [autonomy-profiles.md](./skills/harness-grill/references/autonomy-profiles.md).

**La verificación no depende de que el agente se acuerde.**
- **Hook Stop (Claude Code):** ejecuta `verify.sh --fast` cuando hubo cambios y bloquea mientras falle, hasta tres intentos; después permite detenerse con una advertencia. `--stop-verify off|cloud|always` (por defecto `cloud`: solo sesiones en la nube). Los demás CLIs no cambian.
- **Rutas protegidas:** `--protect 'tests/acceptance/**'` (repetible) hace que editar los archivos que deciden qué pasa requiera aprobación humana.
- **`REVIEW.md`:** reglas breves del revisor que son tuyas (`--review-failure` define qué significa fallar aquí). El revisor lo lee desde `main`, así que una rama no puede cambiar sus propias reglas de revisión, junto con un bloque `Review context` que escribe quien implementa.
- **Sin deuda técnica:** cada hallazgo (`P0`, `P1`, `P2`) se corrige en el mismo cambio que lo encuentra. La única excepción es un `P2` que depende de otra persona, de un proveedor, de un dispositivo físico o de una fecha; indica quién responde y qué lo cierra.
- **Skill `verify`:** cómo ejecutar la app y mostrar evidencia; `task-execution` la exige en cambios que afectan comportamiento o interfaz. Su lista de revisión de interfaz cubre capturas en escritorio y en teléfono táctil.
- **CI opcional:** `--ci github` y `--codeowner @org/equipo` (ver la tabla anterior). El resumen del bootstrap lista los pasos que solo una persona puede hacer en GitHub: proteger la rama por defecto, exigir el job `harness-verify`, exigir revisión de code owners e incluir a los administradores. La protección de ramas, los rulesets y los code owners funcionan en repositorios públicos con GitHub Free; los privados necesitan GitHub Pro, Team o Enterprise, y sin protección `harness-verify` informa en cada PR pero no bloquea la fusión.

**Flujo de trabajo: paquetes, siguiente tarea y bucle.**
- **Paquetes de tareas:** las tareas de `.harness/TASKS.json` que comparten un `package` se entregan juntas en una rama y un PR, con código, pruebas y documentación en el mismo PR; una tarea sin `package` es su propio paquete. `pr` registra el PR en cada tarea del paquete. Estados: `pending`, `in_progress`, `review` (PR abierto, sin fusionar), `done`, `blocked`.
- **`brief.sh` y el índice bajo demanda:** cada sesión empieza con `brief.sh` y encuentra el código mediante `.harness/INDEX.md`, una línea por ruta, en lugar de cargar un recorrido del árbol. Los límites de tamaño mantienen cortos `PROGRESS.md` y el índice; el historial antiguo va a `.harness/PROGRESS_ARCHIVE.md`.
- **`next-task.sh`:** el agente lo ejecuta en vez de preguntar qué sigue (ver la tabla anterior). Una dependencia en `review` cuenta como satisfecha y la nueva rama se apila sobre ella.
- **Bucle de tareas:** `task_loop` en `.harness/autonomy.json` (`bootstrap --task-loop on|off`). Con `on` inicia el siguiente paquete sin preguntar y solo se detiene en compuertas HITL, decisiones de diseño o alcance, escalamientos de revisión o cuando nada es elegible; con `off` lo reporta y espera. Por defecto es `on` en `balanced` y `high-local`, y `off` en `conservative`. Si la clave no existe se asume `off`, así que los proyectos existentes siguen apagados hasta que la agregues.
- **Ramas solo de documentación:** `verify.sh --full` imprime un `WARN:` (el código de salida no cambia) cuando una rama difiere de `main`/`master` solo en documentación. Se silencia con `docs_only_warning: "off"`.
- **Cuando el diseño cambia a mitad de tarea:** el agente lista el flujo y espera tus correcciones, registra la decisión en `DECISIONS.md` y `SPEC.md`, y solo entonces rehace el código.
- **Entornos:** `--environments local-first` agrega una línea a `AGENTS.md` y un ADR (los recursos de nube de pago requieren aprobación del dueño); `cloud` solo registra la elección como `environment_strategy`.

Ver [review-protocol.md](./skills/harness-grill/references/review-protocol.md) y [phase-3-materialize.md](./skills/harness-grill/references/phase-3-materialize.md).

---

## Uso Directo por CLI (macOS, Linux y Windows)

Todos los scripts corren nativamente en **macOS**, **Linux** y **Windows (PowerShell / CMD / Git Bash / WSL)** usando solo Python 3 estándar:

```bash
# macOS / Linux / Git Bash / WSL
bash skills/harness-grill/scripts/audit-env.sh /ruta/a/tu-proyecto

bash skills/harness-grill/scripts/bootstrap-harness.sh \
  --target /ruta/a/tu-proyecto \
  --project mi-app \
  --topology solo --skills all \
  --autonomy balanced \
  --max-cycles 3 \
  --ponytail true \
  --adapters all \
  --stop-verify cloud \
  --protect 'tests/acceptance/**' \
  --review-failure "Totales incorrectos cobrados a un cliente" \
  --ci github --codeowner @acme/platform \
  --task-loop on --environments local-first \
  --never-stage 'private/**' --commit-format short --deliverable-language Spanish

# Diagnóstico y actualización no destructiva (preserva SPEC.md, TASKS.json y AUTONOMY.md; usa --update-skills para refrescar .agents/skills/)
bash /ruta/a/tu-proyecto/scripts/harness/doctor.sh
bash skills/harness-grill/scripts/upgrade-harness.sh --target /ruta/a/tu-proyecto --dry-run

# Dentro del proyecto: inspecciona una skill antes de instalarla, fíjala y compara una skill en una tarea real
bash scripts/harness/skill-lock.sh scan --path /ruta/a/la/skill/descargada --source <owner>/<repo>
bash scripts/harness/skill-lock.sh add --name <skill> --source <owner>/<repo> --ref <commit-o-tag>
bash scripts/harness/eval.sh start --skill <skill> --task T-001

# Convierte un harness existente de 3/4/6 roles al modelo de un agente (los roles pasan a skills; no se borra nada)
bash skills/harness-grill/scripts/upgrade-harness.sh --target /ruta/a/tu-proyecto --migrate-to-skills --dry-run
```

```powershell
# Windows (PowerShell / CMD)
.\skills\harness-grill\scripts\harness.ps1 bootstrap --target C:\ruta\a\tu-proyecto --project mi-app --topology solo --skills all --autonomy balanced --adapters all
.\scripts\harness\harness.ps1 doctor
.\scripts\harness\harness.ps1 smoke-test
.\scripts\harness\harness.ps1 skill-lock verify
.\scripts\harness\harness.ps1 eval start --skill <skill> --task T-001
```

## Validar este Repositorio

```bash
# macOS / Linux
bash skills/harness-grill/scripts/smoke-test.sh --self-test

# Windows
.\skills\harness-grill\scripts\harness.ps1 smoke-test --self-test
```

## Contribuir y Licencia

Consulta [CONTRIBUTING.md](./CONTRIBUTING.md) y [CODE_OF_CONDUCT.md](./CODE_OF_CONDUCT.md). Publicado bajo [Licencia MIT](./LICENSE).
