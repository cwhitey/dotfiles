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
and applications), links dotfiles, installs Zim plugins, and builds bat's theme
cache. Use `bb deps` to install only the Brewfile profile.

Emacs and Doom are not installed by `bb setup`; see [Emacs](#emacs) below.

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
bb bat:cache      # Rebuild bat's theme cache
```

Homebrew manages Zim itself (`brew upgrade zimfw`). Existing Antidote caches
are no longer used. Your aliases, keybindings and Homebrew Pure prompt remain
in use. Other tool integrations in `.zshrc`, such as fnm and SDKMAN, still need
their respective tools installed.

`.zshrc` also runs `wt config shell init zsh` when
[worktrunk](https://worktrunk.dev) (`wt`) is installed; it is
optional and not in the Brewfile.

Use the supported `glow` command for terminal Markdown viewing; it is included
in the Brewfile.

## Colours

The shell, prompt, fzf and bat use ANSI palette colours, so they follow the
terminal's theme. bat (and `less`, `ccat` and delta through it) uses the
`moria-ansi` theme in `modules/bat/themes`, linked to `~/.config/bat`. After
editing a theme, run `bb bat:cache`.

## Per-machine config

These files are sourced if present and stay out of the repository:

- `~/.gitconfig_local`: included at the end of the git config, e.g. a work
  identity scoped with `[includeIf "hasconfig:remote.*.url:…"]`.
- `~/.zshlocal` and `modules/zsh/config/local.zsh` (gitignored): sourced by
  `.zshrc`.

## Emacs

Emacs is not in the Brewfile. Install emacs-plus 31, which
`modules/emacs/scripts/e` expects:

```sh
brew install d12frosted/emacs-plus/emacs-plus@31
```

The Doom config is linked to `~/.config/doom`. Install Doom into
`~/.config/emacs` by following its
[getting started guide](https://github.com/doomemacs/doomemacs/blob/master/docs/getting_started.org),
then run `~/.config/emacs/bin/doom sync` (again after any change to
`packages.el`).

The coding-agent packages (agent-shell, ai-code, claudemacs, roost) use the
Claude Code CLI with its subscription login (`claude login`). Roost also needs
`tmux`, which is in the Brewfile; `M-x roost-doctor` checks its prerequisites.
