# AGENTS.md — Codex CLI Remote Control (SSH + tmux)

## Proyecto

Replicar el control remoto de la CLI de Codex (flujo hosted/relay) mediante SSH + tmux en local.
El agente corre en una sesión tmux del host; el usuario se conecta por SSH y attach-e detach.

Ver `README.md` para la visión general y `codex-remote-control-ssh-tmux.md` para la doc detallada.

## Comandos

Gestionar la sesión (desde el repo):

- `./codex-tmux.sh start` — crear sesión detached
- `./codex-tmux.sh stop` — matar sesión
- `./codex-tmux.sh attach` — attach (bloqueante)
- `./codex-tmux.sh ls` — listar sesiones
- `./codex-tmux.sh resume` — enviar `codex resume --last`
- `./codex-tmux.sh send <texto>` — enviar texto + Enter

Manual (sin script):

- `tmux new-session -d -s codex 'codex'`
- `tmux send-keys -t codex "codex resume --last" Enter`

## Arquitectura

```
SSH cliente ──> SSH servidor ──> tmux session ──> codex
```

Componentes:

- `codex-tmux.sh` — wrapper con `set -euo pipefail`, helpers `has_session()` con target `=$SESSION`.
- `codex-tmux.service` — systemd: `ExecStart=/usr/bin/tmux new-session -d -s codex /usr/local/bin/codex`, `ExecStop` mata la sesión.

## Gotchas

- `tmux has-session -t "=$SESSION"` — el `=` hace match exacto de nombre.
- `start` falla si la sesión ya existe (check previo + exit 1).
- `attach` usa `exec tmux attach-session -t "$SESSION"`.
- `resume`/`send` requieren sesión activa; si no existe, sugieren correr `start`.
- El unit de systemd asume path fijos (`/usr/bin/tmux`, `/usr/local/bin/codex`).
- Errores comunes: `no server running on /tmp/tmux-0/default` → correr `start`.

## Referencias

- `README.md` — resumen del proyecto.
- `codex-remote-control-ssh-tmux.md` — setup completo y troubleshooting.
- `codex-tmux.sh` — implementación del wrapper.
- `codex-tmux.service` — implementación del unit.
