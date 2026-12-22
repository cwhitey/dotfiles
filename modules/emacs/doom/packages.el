;; -*- no-byte-compile: t; -*-
;;; $DOOMDIR/packages.el

;; To install a package with Doom you must declare them here and run 'doom sync'
;; on the command line, then restart Emacs for the changes to take effect -- or
;; use 'M-x doom/reload'.


;; To install SOME-PACKAGE from MELPA, ELPA or emacsmirror:
;(package! some-package)

;; To install a package directly from a remote git repo, you must specify a
;; `:recipe'. You'll find documentation on what `:recipe' accepts here:
;; https://github.com/raxod502/straight.el#the-recipe-format
;(package! another-package
;  :recipe (:host github :repo "username/repo"))

(package! protobuf-mode
  :recipe (:host github :repo "protocolbuffers/protobuf"
           :files ("editors/protobuf-mode.el")))

;; If the package you are trying to install does not contain a PACKAGENAME.el
;; file, or is located in a subdirectory of the repo, you'll need to specify
;; `:files' in the `:recipe':
;(package! this-package
;  :recipe (:host github :repo "username/repo"
;           :files ("some-file.el" "src/lisp/*.el")))

;; If you'd like to disable a package included with Doom, you can do so here
;; with the `:disable' property:
;(package! builtin-package :disable t)

;; You can override the recipe of a built in package without having to specify
;; all the properties for `:recipe'. These will inherit the rest of its recipe
;; from Doom or MELPA/ELPA/Emacsmirror:
;(package! builtin-package :recipe (:nonrecursive t))
;(package! builtin-package-2 :recipe (:repo "myfork/package"))

;; Specify a `:branch' to install a package from a particular branch or tag.
;; This is required for some packages whose default branch isn't 'master' (which
;; our package manager can't deal with; see raxod502/straight.el#279)
;(package! builtin-package :recipe (:branch "develop"))

;; Use `:pin' to specify a particular commit to install.
;(package! builtin-package :pin "1a2b3c4d5e")


;; Doom's packages are pinned to a specific commit and updated from release to
;; release. The `unpin!' macro allows you to unpin single packages...
;(unpin! pinned-package)
;; ...or multiple packages
;(unpin! pinned-package another-pinned-package)
;; ...Or *all* packages (NOT RECOMMENDED; will likely break things)
;(unpin! t)

;; Agent Client Protocol shell for Claude Code, Codex, Gemini, etc.
(package! agent-shell)
(package! acp)
(package! shell-maker)

;; AI Code Interface: unified transient menu over Claude Code, Codex, etc.
(package! ai-code)
;; Terminal backend. Pure elisp, avoids vterm's native module (not enabled in
;; init.el and likely unsupported on Neomacs).
(package! eat)

;; Claude Code in an eat terminal buffer, one session per project.
(package! claudemacs
  :recipe (:host github :repo "cpoile/claudemacs"))

(package! portal
  :recipe (:host github :repo "xiaoxinghu/portal" :branch "stable"))

;; Roost: run coding agents in git worktrees + tmux, drawn with Ghostel.
(package! ghostel)
(package! ghostel-tmux :recipe (:host github :repo "dakra/ghostel-tmux"))
(package! roost
  :recipe (:host github :repo "csheaff/roost" :files ("roost*.el" "scripts")))

;; M-x Machina: persistent, named coding agents with worktrees (not on MELPA).
;; Recipe mirrors upstream packaging/mx-machina so the `mxm` CLI and Claude hook
;; bridge ship with the build. Interfaces (agent-shell/acp/shell-maker/eat) are
;; declared above.
(package! mx-machina
  :recipe (:host github :repo "eliraz-refael/m-x-machina"
           :files (:defaults ("scripts" "scripts/claude-events.py"
                                        "scripts/mxm"
                                        "scripts/emacs-agents"))))
