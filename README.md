# Codex CLI — Remote Control vía SSH + tmux

## Intención

El control remoto basado en hosted/relay de la CLI de Codex fue deshabilitado por la empresa.
Este proyecto replica ese mismo flujo de trabajo de forma local: el **agente de Codex** corre en una
**sesión tmux** del host y el usuario lo conecta por **SSH**, attach-e detach, sin perder el contexto.

Flujo:

```
Cliente SSH ──> Servidor SSH ──> tmux (sesión detached) ──> codex (agente)
```

## Implementación

| Archivo | Rol |
|---|---|
| `codex-tmux.sh` | Wrapper bash para gestionar la sesión tmux (`start`, `stop`, `attach`, `ls`, `resume`, `send`) |
| `codex-tmux.service` | Unit de systemd para levantar la sesión automáticamente en boot |
| `codex-remote-control-ssh-tmux.md` | Documentación detallada: prerequisites, setup, troubleshooting |

- El agente corre en el host con la CLI de Codex instalada y autenticada (`~/.codex`).
- La sesión tmux persiste independiente de la conexión SSH (detach = sobrevive a disconnects).
- Se puede operar sin attach vía `tmux send-keys` (p. ej. para `codex resume --last`).

### Overrides de entorno

- `CODEX_TMUX_SESSION` — nombre de la sesión (default: `codex`)
- `CODEX_TMUX_CMD` — comando a ejecutar (default: `codex`)
- `CODEX_TMUX_ARGS` — args extra (p. ej. `--model gpt-5`)

## Uso rápido

```bash
./codex-tmux.sh start
./codex-tmux.sh attach
```

Flujo diario: `start` → `attach` → trabajar → `Ctrl+b d` para detach.

## Troubleshooting

- `no server running on /tmp/tmux-0/default` → no hay sesión: `./codex-tmux.sh start`.
- Agente colgado → detach y reiniciar: `./codex-tmux.sh stop && ./codex-tmux.sh start`.
- Scrollback → copy mode tmux: `Ctrl+b [`.

Ver `codex-remote-control-ssh-tmux.md` para los detalles completos.
