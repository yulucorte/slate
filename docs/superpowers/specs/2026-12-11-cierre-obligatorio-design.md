# Cierre obligatorio por PR de documentación (FEAT-011, slate 1.11.0)

## Intención

Felipe (2026-12-11): "los cierres de documentación quiero que sean necesarios,
así viajen en otro PR, pero necesitamos que se vuelvan sí o sí necesarios".
Origen: phlou-app ya cierra a mano con un PR aparte (PR #907 código → PR #908
`chore/cierre-bug-276`, "docs: BUG-276 cerrado (PR #907 verificado en prod)"),
pero nada lo exige y las tarjetas quedan abiertas con el código ya en producción
(FEAT-478/479/480 seguían en in-progress estando en prod).

## Objetivos

1. Una tarjeta (FEAT → done, BUG → fixed) solo se cierra en un commit que viaja
   por un PR: nunca directo en la rama por defecto.
2. El cierre deja escrito qué documentación tocó (o "ninguna", explícito).
3. Lo que está terminado pero sin cerrar se ve en cada sesión hasta que se cierre.

## No-objetivos

- Exigir que el PR de cierre sea distinto del de código: puede ir en el mismo
  PR o en otro ("así viajen en otro PR").
- Escribir el número del PR de cierre en el archivo: es huevo-y-gallina (el
  número existe solo después de abrir el PR). El PR de cierre se lee del merge
  en git.
- Exigir PR de código: tarjetas solo-docs (spec, plan, auditoría) no lo tienen.
- Retrofit de tarjetas viejas: solo aplica a cierres de aquí en adelante
  (move-card.sh solo valida lo que mueve).
- Bloquear trabajo nuevo con cierres pendientes (phlou: choca con hotfix y con
  "un solo PR abierto a la vez"). Se avisa en el arranque, no se bloquea.
- Estado wontfix/duplicate, reapertura por revert, rotación de history,
  next-id contra origin: quedan en ideas/inbox.md.

## Diseño

### 1. `scripts/move-card.sh` (donde ya muerde todo lo demás)

Al mover a `done` (FEAT) o `fixed` (BUG), además de las reglas actuales:

- **Rama**: se niega si la rama actual es la rama por defecto del remoto
  `origin` (`git symbolic-ref refs/remotes/origin/HEAD`; si no existe la
  referencia, se asume `main` y `master`). Mensaje: crea una rama de cierre
  (p. ej. `chore/cierre-<id>`) y súbela por PR. HEAD desacoplado también se
  rechaza (no hay rama que subir).
  - Sin remoto `origin` no hay PR posible: se permite. Decisión mía; si no, un
    repo solo-local quedaría sin forma de cerrar nunca.
- **Docs**: exige `- **Docs**: <archivos de documentación tocados> | ninguna`
  no vacío. `none`/`ninguna`/`ninguno` son válidos y explícitos.

### 2. `hooks/session-start.sh`: línea de deuda

`## Cierres pendientes: N (IDs) — ciérralos con move-card.sh en una rama + PR`

Pendiente =
- FEAT en `in-progress.md` con al menos una subtarea y todas `[x]` o `[-]`
  válidas (misma regla que move-card), o
- BUG en `open.md` con `Fix` y `Commit` llenos y distintos de `none`.

Se lee de `origin/<default>` con `git show` (sin fetch: barato y sin red) y cae
al árbol local si no hay remoto. Así un cierre hecho en una rama sigue
"pendiente" hasta que se mergea, que es justo la definición de cerrado.
Main local atrasado no importa porque no se lee main local. Ceiling conocido:
sin `git fetch`, `origin/<default>` puede estar atrasado; un arranque fresco
tras `git pull`/`fetch` lo corrige.

Silencioso cuando no hay pendientes.

### 3. Documentación

`docs/feature-format.md`, `docs/bug-format.md`, skills `managing-feature-list`
y `tracking-bugs`, regla nueva en `AGENTS.md` y `templates/AGENTS.md`,
CHANGELOG, versión 1.11.0.

## Enfoques considerados

- **A (elegido)**: move-card se niega en la rama por defecto + campo `Docs` +
  aviso de pendientes en el arranque. Muerde donde ya muerden las reglas;
  barato; no requiere `gh`.
- B: guardián bloquea comandos mientras haya cierres pendientes. Descartado:
  frena hotfix y choca con flujos de un PR a la vez.
- C: verificar con `gh` que el PR de cierre está mergeado. Descartado: depende
  de red y de GitHub; `origin/<default>` ya es la prueba.
