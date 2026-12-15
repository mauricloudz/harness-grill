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

---

## Las 3 Fases de Harness Grill

1. **Fase 1 — Grill de Idea & Planificación (`grill-me`):** Entrevista secuencial sobre negocio, alcance MVP vs fases futuras, arquitectura/stack, restricciones críticas y riesgos. Genera `.harness/SPEC.md` y un backlog atómico `.harness/TASKS.json` y solicita tu aprobación.
2. **Fase 2 — Grill del Arnés Agnóstico:** Elige las **skills de dominio** del proyecto para el modelo por defecto `solo` (**un agente, muchas skills y un revisor independiente**: `frontend-ui`, `backend-db`, `ai-integrations`, `e2e-verify`; los equipos de `3`, `4` o `6` roles quedan como opción heredada), preservando siempre un **Senior Reviewer en contexto fresco, solo lectura y modelo de máximo razonamiento** como único subagente, integración opcional de [`DietrichGebert/ponytail`](https://github.com/DietrichGebert/ponytail), política `P0/P1/P2` con tope de ciclos antes de escalar, flujo Git y pirámide de QA.
3. **Fase 3 — Auditoría, Declaración de Autonomía & Preparación del Ambiente:** Audita tu entorno local (`git`, runtimes, CLIs), negocia permisos explícitos, hooks `PreToolUse`/`Stop`, denylist de comandos destructivos/secretos y compuertas HITL en `.harness/AUTONOMY.md` + `.harness/autonomy.json`, materializa **SSOT + Thin Adapters**, corre `smoke-test.sh` y deja el repo listo para `T-001`.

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
  --adapters all

# Diagnóstico y actualización no destructiva (preserva SPEC.md, TASKS.json y AUTONOMY.md; usa --update-skills para refrescar .agents/skills/)
bash /ruta/a/tu-proyecto/scripts/harness/doctor.sh
bash skills/harness-grill/scripts/upgrade-harness.sh --target /ruta/a/tu-proyecto --dry-run

# Convierte un harness existente de 3/4/6 roles al modelo de un agente (los roles pasan a skills; no se borra nada)
bash skills/harness-grill/scripts/upgrade-harness.sh --target /ruta/a/tu-proyecto --migrate-to-skills --dry-run
```

```powershell
# Windows (PowerShell / CMD)
.\skills\harness-grill\scripts\harness.ps1 bootstrap --target C:\ruta\a\tu-proyecto --project mi-app --topology solo --skills all --autonomy balanced --adapters all
.\scripts\harness\harness.ps1 doctor
.\scripts\harness\harness.ps1 smoke-test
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
