#!/usr/bin/env bash
# FEAT-011: el arranque lista tarjetas terminadas sin cerrar, leyendo de
# origin/<default> cuando existe (un cierre en una rama sigue pendiente).
set -uo pipefail

PLUGIN_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
HOOK="$PLUGIN_ROOT/hooks/session-start.sh"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
FAILED=0
pass() { echo "PASS: $1"; }
fail() { echo "FAIL: $1"; FAILED=1; }

R="$TMP/r"
mkdir -p "$R/docs/slate/progress" "$R/docs/slate/features" "$R/docs/slate/bugs"
touch "$R/docs/slate/progress/history.md" "$R/docs/slate/progress/current.md"
cat > "$R/docs/slate/features/in-progress.md" <<'X'
# In progress

## FEAT-001: terminada
- **Status**: in_progress

### Subtasks
- [x] FEAT-001.1: a
- [-] FEAT-001.2: b (descartada: no aplica)

## FEAT-002: a medias
- **Status**: in_progress

### Subtasks
- [x] FEAT-002.1: a
- [ ] FEAT-002.2: b

## FEAT-003: sin subtareas
- **Status**: in_progress
X
cat > "$R/docs/slate/bugs/open.md" <<'X'
# Open

## BUG-001: arreglado
- **Status**: open
- **Fix**: PR #9
- **Commit**: abc1234

## BUG-002: sin arreglar
- **Status**: open
- **Fix**: none
- **Commit**: none
X

ctx() { echo '{"source":"startup"}' | CLAUDE_PROJECT_ROOT="$R" bash "$HOOK" \
  | python3 -c "import json,sys;print(json.load(sys.stdin)['hookSpecificOutput']['additionalContext'])"; }

# 1. sin origin: arbol local
OUT=$(cd "$R" && git init -q -b main . && ctx)
echo "$OUT" | grep -q "Cierres pendientes: 2 (FEAT-001,BUG-001)" \
  && pass "sin origin lista terminadas sin cerrar del arbol local" || fail "local: $OUT"

# 2. con origin: manda origin/main, no el arbol local
G="git -C $R -c user.email=t@t -c user.name=t"
$G add -A && $G commit -qm base
git clone -q --bare "$R" "$TMP/o.git"
git -C "$R" remote add origin "$TMP/o.git" && git -C "$R" fetch -q origin
git -C "$R" remote set-head origin main >/dev/null
git -C "$R" checkout -q -b chore/cierre
printf '# Open\n' > "$R/docs/slate/bugs/open.md"   # cerrado en la rama, aun no mergeado
OUT=$(ctx)
echo "$OUT" | grep -q "Cierres pendientes: 2 (FEAT-001,BUG-001)" \
  && pass "cierre en rama sigue pendiente hasta el merge" || fail "rama: $OUT"

# 2b. origin/HEAD colgando (rama borrada): cae a origin/main, no oculta pendientes
git -C "$R" symbolic-ref refs/remotes/origin/HEAD refs/remotes/origin/borrada
OUT=$(ctx)
echo "$OUT" | grep -q "Cierres pendientes: 2 (FEAT-001,BUG-001)" \
  && pass "origin/HEAD colgando cae a origin/main" || fail "colgando: $OUT"
git -C "$R" symbolic-ref -d refs/remotes/origin/HEAD
OUT=$(ctx)
echo "$OUT" | grep -q "Cierres pendientes: 2 (FEAT-001,BUG-001)" \
  && pass "sin origin/HEAD usa origin/main" || fail "sin HEAD: $OUT"
git -C "$R" remote set-head origin main >/dev/null

# 3. mergeado en origin: deja de estar pendiente
$G commit -qam cierre && git -C "$R" push -q origin chore/cierre:main && git -C "$R" fetch -q origin
OUT=$(ctx)
echo "$OUT" | grep -q "Cierres pendientes: 1 (FEAT-001)" \
  && pass "cierre mergeado sale de la lista" || fail "merge: $OUT"

# 4. nada pendiente: silencio
printf '# In progress\n' > "$R/docs/slate/features/in-progress.md"
$G commit -qam cierre2 && git -C "$R" push -q origin chore/cierre:main && git -C "$R" fetch -q origin
OUT=$(ctx)
echo "$OUT" | grep -q "Cierres pendientes" && fail "sin pendientes debe callar: $OUT" || pass "sin pendientes no hay linea"

[ "$FAILED" -eq 0 ] && { echo "All pending-close tests passed."; exit 0; }
exit 1
