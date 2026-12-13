# Dotfiles

Zsh, tmux, Neovim, and desktop settings for macOS and Linux. The packages in
[shared](shared), [macos](macos), and [linux](linux) mirror their destination
paths in your home directory. [Examples](examples) holds the CMake and Clang
templates and a Windows VsVim profile.

## Install

Install GNU Stow, Git, Zsh, tmux 3.3 or later, and Neovim 0.12 or later.
Install fzf for the tmux project picker and ripgrep for editor search.

```sh
./install --list
./install --dry-run
./install
```

The default packages are `zsh`, `tmux`, `nvim`, and `tools`. Pass package
names to choose what to link. Stow reports conflicts with existing files
before installing packages. To preview in an empty directory, pass
`--target DIR` and optionally `--platform macos` or `--platform linux`.

```sh
./install yazi ghostty               # macOS or Linux
./install ghostty-macos karabiner    # macOS
./install cursor neofetch            # Linux
./install --restow nvim             # Refresh links after paths change
./install --delete yazi
```

When using Stow directly, specify your home directory as the target. From the
repository root, `stow -d "$PWD/shared" -t "$HOME" nvim` installs the same
Neovim package as `./install nvim`. Stow otherwise defaults to the parent
of its package directory.

If upgrading from the previous layout, check where `~/.config/nvim` points.
If it is a symlink to this checkout's old `nvim/.config/nvim` package, unlink
that old symlink before running `./install nvim`. Back up standalone
configuration files before replacing them.

## Daily use

- **Zsh** loads the matching OS file, shared aliases and functions, completion,
  and the prompt. Put machine settings in `~/.zshrc.local`. The shell uses fzf
  integration and packaged Zsh plugins when installed. It also reads plugins
  from `${XDG_DATA_HOME:-$HOME/.local/share}/zsh/plugins`.
- **tmux** uses **Ctrl+A** as its prefix. Use **Prefix f** or **Ctrl+F** in Zsh
  for the project picker, **Prefix Ctrl+S** for sessions, and **Prefix w** for
  windows. `tmux-sessionizer.sh` also works from a plain terminal. Each new
  project session starts with one shell window. Set `TMUX_PROJECT_DIRS` to a
  colon-separated list of project roots.
  Use `~/.tmux.conf.local` for overrides. [TPM](https://github.com/tmux-plugins/tpm)
  loads Rosé Pine and Vim pane navigation when installed.
- **Neovim** uses the [shared LazyVim config](shared/nvim/.config/nvim), with
  plugin settings in `lua/plugins`. [snacks.lua](shared/nvim/.config/nvim/lua/plugins/snacks.lua)
  owns the WHIP NAE NAE dashboard and its shortcuts. The lockfile pins the
  plugins Neovim installs on first launch.
- **Project templates** are copied into the current directory by `cpphere`
  and `cmakehere`. `ff` opens Yazi and changes to the directory you exit from.

Blink shows completions from language servers, buffers, snippets, and paths.
**Ctrl+Space** opens the menu on demand, and **Ctrl+N/P** move through the menu.
It highlights the first suggestion and colors items by kind. **Enter** accepts
the highlighted suggestion. **Tab** advances a
snippet, applies a Sidekick next edit, or accepts an inline LSP suggestion.
**Space u t** toggles the bundled undo
tree. **Space o l** opens the Trouble symbols outline. **Space c f** applies
a sole quick fix or prompts when several are available.

FFF handles file and text search. **Space s f** finds files, **Space s g**
greps, **Space s z** fuzzy-greps, and **Space s w** greps the current word or
visual selection. **Space f F**, **Space s G**, and **Space s W** use the
current directory. **Space s b** searches the current buffer with Snacks.
Use **Space g d** to compare the working tree with a branch in Diffview.

**Space o b** builds a CMake Debug target or runs `jai build.jai`.
**Space o r** picks an Overseer task discovered from the workspace, including
tasks in `.vscode/tasks.json`. Use `:ProjectRun Task Name` to run a task by
name. Task output opens in the terminal dock, and build diagnostics are
available in quickfix with **Space x q**. **Space o R** reruns the last project task,
and **Space o w** toggles the task list. **Space o d** builds CMake Debug
and launches the project's `Debug (CMake)` profile from `.vscode/launch.json`
with CodeLLDB and an integrated terminal. Use `:ProjectDebug` with arguments
to override that profile's arguments for one launch.

Go and Jai tooling are enabled by default. On a machine that should skip
either language, create `~/.config/nvim/local.json` and restart Neovim.

```json
{ "go": false, "jai": false }
```

Omit either key to keep that language enabled. A Go-disabled machine uses
its own Lazy lockfile under Neovim's state directory. When Jai is enabled,
Neovim starts Jails if `jails` is on `PATH`.

## Desktop settings

Use AeroSpace or yabai/skhd for macOS window management. `yabai-float-app`
adds the frontmost application to the optional list at `~/floating_apps.txt`.
Ghostty has an optional macOS overlay and accepts overrides in
`~/.config/ghostty/config.local`. `ghostty-cycle-theme` writes a local
theme selection.

From a GNOME session on Linux, apply the workspace bindings with
`dconf load / < linux/gnome/workspaces.dconf`.

The layout draws on [thoughtbot's dotfiles](https://github.com/thoughtbot/dotfiles)
and the [LazyVim starter](https://github.com/LazyVim/starter).
