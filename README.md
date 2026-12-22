# Dotfiles

These dotfiles can be linked with the Babashka linker:

```sh
bb link --dry-run
bb link
```

Link definitions live in `link.config.edn`; the implementation is in `link/`.
Run `bb link --help` for options; `./link/link.clj` can also be invoked directly.
Run the local linker tests with `bb link/tests/link-results-tests.clj`, or the
container tests with `bb link/tests/run.clj`.

## New-machine setup

Install Homebrew and Babashka manually, then initialise Homebrew's shell
environment. From this repository, run:

```sh
bb setup
```

`bb setup` installs the full [Brewfile](modules/osx/Brewfile) (command-line tools
and applications), links dotfiles, and installs Zim plugins. Use `bb deps` to
install only the Brewfile profile.

Doom is not installed by `bb setup`; see [Emacs](#emacs) below.

Plugins are declared in `modules/zsh/.zimrc` (linked to `~/.zimrc`). Edit that
list to add or remove plugins, then open a new terminal: Zim installs missing
modules and regenerates its loader when the list changes. Downloads and generated
files live in `~/.zim`, outside the repository.

Run these tasks from the repository:

```sh
bb tasks          # Show available tasks
bb link           # Link dotfiles and clean broken links
bb deps           # Install the Homebrew profile
bb setup          # deps, link, shell:install and bat:cache
bb shell:install  # Install missing plugins and regenerate the loader
bb shell:update   # Update plugins and regenerate the loader
```

Homebrew manages Zim itself (`brew upgrade zimfw`). Existing Antidote caches
are no longer used. Your aliases, keybindings and Homebrew Pure prompt remain
in use. Other tool integrations in `.zshrc`, such as fnm and SDKMAN, still need
their respective tools installed.

Use the supported `glow` command for terminal Markdown viewing; it is included
in the Brewfile.

## Per-machine config

These files are sourced if present and stay out of the repository:

- `~/.gitconfig_local`: included at the end of the git config, e.g. a work
  identity scoped with `[includeIf "hasconfig:remote.*.url:…"]`.
- `~/.zshlocal` and `modules/zsh/config/local.zsh` (gitignored): sourced by
  `.zshrc`.

## Rex

`modules/rex` is linked to `~/.config/rex`: `init.lua` (key bindings, the
`worktree_new` action, resume rules) and `bin/` scripts. After editing
`init.lua`, run `rex config reload`.

Appearance (theme, font, tab and sidebar layout) is set in the app's Settings and
is not part of the config file.

## Emacs

The Doom config is linked to `~/.config/doom`. Install Doom into
`~/.config/emacs` by following its
[getting started guide](https://github.com/doomemacs/doomemacs/blob/master/docs/getting_started.org),
then run `~/.config/emacs/bin/doom sync` (again after any change to
`packages.el`).

The coding-agent packages (agent-shell, ai-code, claudemacs, roost) use the
Claude Code CLI with its subscription login (`claude login`). Roost also needs
`tmux`, which is in the Brewfile; `M-x roost-doctor` checks its prerequisites.
