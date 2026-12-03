# Contributing to Harness Grill

Thanks for helping make **Harness Grill** sharper, simpler, and more reliable across agentic CLIs.

## Ground Rules

1. **Keep it portable and dependency-free:** Scripts under `skills/harness-grill/scripts/` must run on macOS, Linux, and Windows (PowerShell/CMD/WSL) using Python 3 stdlib and thin OS wrappers.
2. **Preserve SSOT + Thin Adapters:** Never duplicate role instructions or policies across `.agents/`, `.claude/`, and `.codex/`. Update templates or `sync-adapters.sh` instead.
3. **Preserve the Senior Reviewer invariant:** Every topology must retain a fresh-context, read-only `senior-reviewer` on the top reasoning tier.

## Commit & Pull Request Conventions

- Use **Conventional Commits** with short, concise descriptions:
  - `feat: add worktree helper to bootstrap script`
  - `fix: handle quoted env paths in guard-pretool`
  - `docs: clarify codex hook trust step`
  - `ci: validate sitemap urls on pull requests`
- Write commits and PR descriptions in your own voice. **Do not include automated agent co-authorship trailers** (`Co-Authored-By:` for AI tools) in commits or pull requests.

## Local Validation

Run the full self-test suite before opening a PR:

```bash
for f in skills/harness-grill/scripts/*.sh; do bash -n "$f"; done
bash skills/harness-grill/scripts/smoke-test.sh --self-test
```
