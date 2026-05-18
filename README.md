# tmux-dev

Personal tmux + Nx workflow tooling. A single `dev <project>` opens a tmux
session per worktree with three windows: `ai-agent` (running `claude`), `run`
(for spawned servers), and `zed` (a button that points the running Zed window
at this worktree).

## What's here

| File                          | Installs to                       | What it does                                                                |
| ----------------------------- | --------------------------------- | --------------------------------------------------------------------------- |
| `tmux.conf`                   | `~/.tmux.conf`                    | Prefix `Ctrl-Space`, base-index 1, Catppuccin Mocha status, all key binds.  |
| `bin/dev`                     | `~/.local/bin/dev`                | `zoxide` + `fzf` directory picker; creates the per-worktree tmux session.   |
| `bin/nxr`                     | `~/.local/bin/nxr`                | Nx target picker (fzf) with custom commands, pino-pretty piping, restart-by-title. |
| `bin/tmux-focus-zed`          | `~/.local/bin/tmux-focus-zed`     | `zeditor --reuse <dir>` — repoints the running Zed window to a worktree.    |
| `bin/tmux-git-branch`         | `~/.local/bin/tmux-git-branch`    | Emits current git branch for the focused pane's cwd (used in status-right). |

## Install

```sh
git clone <repo-url> ~/Projects/tmux-dev
cd ~/Projects/tmux-dev
./install.sh
```

`install.sh` is idempotent: re-running it skips already-linked targets and
backs up any pre-existing real files to `<file>.bak.<unix-timestamp>`.

## Dependencies

Required: `tmux` (3.6+), `bash`, `git`, `fzf`, `jq`, `zoxide`, `zed`
(`zeditor` CLI), `claude` (Claude Code CLI).

Optional:

- `pino-pretty` — auto-piped for the `*-api:serve` targets in `nxr`.
- `lando` — used by the `custom:db-set-user` command in `nxr` (Prisma /
  Postgres workflow specific to my Nx workspace).
- `npx` or a workspace-local `nx` binary.

## Key bindings (after install)

| Bind            | Action                                                                  |
| --------------- | ----------------------------------------------------------------------- |
| `Ctrl-Space`    | Prefix.                                                                 |
| `prefix r`      | Open the `nxr` target picker in a centered popup.                       |
| `prefix R`      | Reload the target of the currently-focused pane in the `run` window.    |
| `prefix C`      | New window running `claude` (named `ai-agent`).                         |
| `prefix |`      | Vertical split, preserving cwd.                                         |
| `prefix -`      | Horizontal split, preserving cwd.                                       |

Plus the `zed` window in any `dev`-created session acts as a button: clicking
or selecting it points Zed at this session's worktree and bounces tmux back
to the previously-active window.

## Notes

Tested on Arch Linux + Hyprland + kitty. The Zed reuse behavior depends on
the `--reuse` flag (undocumented but supported in Zed 1.0.1+).
