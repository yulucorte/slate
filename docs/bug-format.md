# Bug Format Reference

## Full schema

    ## BUG-XXX: <Title>
    - **Status**: open | fixed
    - **Severity**: low | medium | high | critical
    - **Reported-by**: <name/@handle>
    - **Detected**: YYYY-MM-DD
    - **Where**: <file/module/screen>
    - **Root cause**: <free text; "unknown" until diagnosed>
    - **Fix**: <free text describing the fix>
    - **Commit**: <sha or branch>          (none until fixed)
    - **Related feature**: FEAT-XXX         (optional)
    - **Fixed**: YYYY-MM-DD                 (only when Status: fixed)
    - **Docs**: <docs touched> | ninguna    (required to move to fixed)

## ID rules

- IDs are zero-padded to 3 digits: `BUG-001`, `BUG-042`, `BUG-100`.
- IDs are IMMUTABLE once assigned. Never renumber.
- Numbering is independent of `FEAT-XXX` — the two sequences never collide by design, but there is no requirement that they interleave.
- To get the next available ID, run `scripts/next-id.sh BUG`: it takes the max
  over the live files, the reservations in `.git/slate-ids/` and local/remote
  branch names, reserves the next number and prints it. Never read the files
  whole. `fixed-archive-*.md` is never needed because archiving moves oldest
  entries only (see `docs/archiving.md`). Fallback without the script: bounded
  `grep` over the live files + `scripts/reserve-id.sh BUG-NNN`.

## Movement rules

| From | To | Required |
|---|---|---|
| `open.md` | `fixed.md` | `Fix`, `Commit`, `Fixed:` date and `Docs:` all set, on a non-default branch merged by PR |
| Any | Edit `fixed.md` | **FORBIDDEN** — bugs don't reopen. File a new `BUG-XXX` if it recurs; reference the earlier one in Notes. |
| `fixed.md` (>40 entries) | `fixed-archive-YYYYHn.md` | Bulk move of oldest entries only. NOT an edit — see [`docs/archiving.md`](archiving.md) |

## Closing

Closing is mandatory and travels by PR (FEAT-011): `move-card.sh` refuses to move to `fixed` on the default branch of `origin` (or a detached HEAD) and without a `Docs:` field. Move the card on a branch (the code PR's own branch, or a separate one such as `chore/cierre-<id>`) and merge it by PR. Until that merge lands on `origin/<default>`, session start lists the card under "Cierres pendientes". Repos without an `origin` remote are exempt (no PR possible).

## Examples

### Open bug

    ## BUG-001: Login button unresponsive on Safari
    - **Status**: open
    - **Severity**: high
    - **Reported-by**: @felipe
    - **Detected**: 2026-07-01
    - **Where**: src/components/LoginButton.tsx
    - **Root cause**: unknown
    - **Fix**: none
    - **Commit**: none
    - **Related feature**: FEAT-007

    ### Notes
    Only reproduces on Safari 17, not Chrome/Firefox.

### Fixed bug

    ## BUG-002: Off-by-one in pagination
    - **Status**: fixed
    - **Severity**: medium
    - **Reported-by**: @felipe
    - **Detected**: 2026-06-20
    - **Where**: src/api/paginate.py
    - **Root cause**: `page * limit` used instead of `(page - 1) * limit`
    - **Fix**: Corrected offset calculation, added regression test
    - **Commit**: a1b2c3d
    - **Fixed**: 2026-06-21
    - **Docs**: ninguna

    ### Notes
    Verified with test_paginate.py::test_second_page.
