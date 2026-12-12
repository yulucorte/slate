# Ideas inbox

<!-- Raw, untriaged ideas. Add via slate:managing-ideas (capture) or /idea.
     Run /ideas-triage to group by area and decide: promote to a feature,
     archive, or leave pending. Lines are removed once promoted or archived. -->
- 2026-08-13 14:14 — Herramienta de búsqueda tipo mem_search de Engram sobre docs/slate/ (buscar decisiones pasadas en cualquier momento de la sesión, no solo lo que se inyecta al inicio) + posible "apunte libre" fuera de features/bugs/ideas. Evaluar si hace falta antes de construir — hoy se puede buscar a mano con Grep. Surgió en brainstorming de 2026-08-13 sobre Slate + Superpowers (docs/superpowers/notes/2026-08-01-slate-vs-gentle-ai-contexto.md).
- 2026-12-11 — (phlou P1) Contexto al arrancar caro: history inyectado = solo título + 1 línea por bloque (detalle a demanda); bugs abiertos = conteo + N más recientes/graves, no lista completa (phlou inyecta 33 IDs).
- 2026-12-11 — (phlou P2) Aviso "history.md: N/40 bloques — rota" se repite en cada arranque y nadie lo resuelve (phlou 129/40): rotar automático a history-AAAA-MM.md al drenar, o quitar el aviso si no es accionable.
- 2026-12-11 — (phlou P3) Slate asume que puede escribir en el árbol actual; en repos con main protegida (rama-gate) session-end choca. Detectar main protegida y avisar "pendiente de drenar en la próxima rama" en vez de escribir.
- 2026-12-11 — (phlou P4) Estado vivo desincronizado: in-progress lista tarjetas ya en prod (FEAT-478/479/480 en phlou). Chequeo barato al cerrar ("¿todas las subtareas Verified y PR mergeado? ¿mover?") + tipo de pendiente "cierre de worktree/verificación en prod" distinto de FEAT/BUG.
- 2026-12-11 — (phlou P6) Colisión de IDs entre sesiones/worktrees paralelos: next-id.sh debería mirar también origin/main y ramas abiertas (git fetch + ls-tree) antes de dar el número, o reservar ID.
- 2026-12-11 — (phlou P7) Cierre toca muchos archivos (in-progress, current, history, open/fixed, subagents): un solo comando que haga todas las escrituras de un cierre (move-card + entrada done/fixed + línea history) en una pasada.
