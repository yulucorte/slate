# Project protocol

This project uses **Superpowers** + **slate**.

## State files

| File | Purpose |
|---|---|
| `docs/slate/progress/current.md` | In-flight work (updated during session, drained at end) |
| `docs/slate/progress/history.md` | Append-only session log |
| `docs/slate/features/backlog.md` | Not started |
| `docs/slate/features/in-progress.md` | Active work |
| `docs/slate/features/done.md` | Completed — NEVER edit |
| `docs/slate/bugs/open.md` | Open bugs, being diagnosed or fixed |
| `docs/slate/bugs/fixed.md` | Fixed bugs — NEVER edit |
| `docs/slate/ideas/inbox.md` | Raw captured ideas, not yet triaged |
| `docs/slate/ideas/triaged.md` | Triage decisions — NEVER edit |
| `*-archive-YYYYHn.md` | Rotated history (done/fixed/history). Append-only, NEVER bulk-loaded — grep on demand |

## Rules

1. Features move: backlog → in-progress → done. Never skip in-progress.
2. A feature goes to done only when ALL subtasks are `[x]` (or `[-]` moved `→ FEAT-YYY` / `(descartada: <motivo>)`) AND `Verified: <date>` is set.
3. Never edit done.md. Create a new feature with `Supersedes: FEAT-XXX`.
4. Feature IDs (FEAT-XXX) are immutable.
5. After a Superpowers plan is written, derive feature entries via `breaking-down-features`.
6. A bug moves to `docs/slate/bugs/fixed.md` only when `Fix`, `Commit`, and `Fixed: <date>` are all set.
7. Never edit `docs/slate/bugs/fixed.md` or `docs/slate/ideas/triaged.md`. Bugs don't reopen — file a new `BUG-XXX`. Ideas triage decisions are permanent — re-triage produces new log lines, not edits.
8. Capture ideas into `docs/slate/ideas/inbox.md` immediately when raised; don't categorize until `/ideas-triage` runs.
9. Never read `done.md`/`fixed.md` whole to compute the next ID — use the bounded `grep` from the slate skills.
10. When `done.md`/`fixed.md`/`history.md` pass ~40 entries, bulk-move the oldest into `*-archive-YYYYHn.md` (see the plugin's `docs/archiving.md`). A bulk move of intact entries is not an edit.
11. Closing a card is mandatory and travels by PR: `move-card.sh` moves to done/fixed only on a non-default branch and with `Docs:` set. Session start lists finished-but-unclosed cards as "Cierres pendientes" until the PR lands on `origin/<default>`.

## Project-specific

- TODO(user): describe the project's domain.
- TODO(user): list verification commands.
