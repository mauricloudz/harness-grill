# Contributing to Harness Grill

Thanks for helping make **Harness Grill** sharper, simpler, and more reliable across agentic CLIs.

## Ground Rules

1. **Keep it portable and dependency-free:** Scripts under `skills/harness-grill/scripts/` must run on macOS, Linux, and Windows (PowerShell/CMD/WSL) using Python 3 stdlib and thin OS wrappers.
2. **Preserve SSOT + Thin Adapters:** Never duplicate instructions or policies across `.agents/`, `.claude/`, and `.codex/`. Update templates or `sync-adapters.sh` instead.
3. **Preserve the Senior Reviewer invariant:** Every harness must retain a fresh-context, read-only `senior-reviewer` on the top reasoning tier.
4. **Fewer agents, more skills:** New expertise goes into a project skill template (`templates/project-skills/`), not a new agent or role. A new subagent is justified only by isolation needs (separate context or stricter permissions).
5. **Keep instructions lean:** Define each rule once and reference it elsewhere, give every skill a `description` that says when to use it ("Use when…"), and keep a fresh harness within the `instruction_budget` checked by `doctor`. Write rules in plain sentences: templates must not shout (`IMPORTANT`, `MUST`, `NEVER`, `ALWAYS`, `CRITICAL`, `DO NOT`), which `doctor` reports as `instruction_style`.

## Commit & Pull Request Conventions

- Use **Conventional Commits** with short, concise descriptions:
  - `feat: add worktree helper to bootstrap script`
  - `fix: handle quoted env paths in guard-pretool`
  - `docs: clarify codex hook trust step`
  - `ci: validate sitemap urls on pull requests`
- Write commits and PR descriptions in your own voice. **Do not include automated agent co-authorship trailers** (`Co-Authored-By:` for AI tools) in commits or pull requests.

- Add user-facing changes to `CHANGELOG.md` under `## [Unreleased]`, and update `README.md` and `README.es.md` together.

## Local Validation

Run the full self-test suite before opening a PR:

```bash
for f in skills/harness-grill/scripts/*.sh; do bash -n "$f"; done
bash skills/harness-grill/scripts/smoke-test.sh --self-test
```

```powershell
# Windows (PowerShell / CMD)
.\skills\harness-grill\scripts\harness.ps1 smoke-test --self-test
```

CI runs the suite on Linux, macOS, and Windows for every pull request.
