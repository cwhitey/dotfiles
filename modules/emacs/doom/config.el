;;; $DOOMDIR/config.el -*- lexical-binding: t; -*-

;; Place your private configuration here! Remember, you do not need to run 'doom
;; sync' after modifying this file!


;; Some functionality uses this to identify you, e.g. GPG configuration, email
;; clients, file templates and snippets.
(setq user-full-name "Callum White"
      user-mail-address "callumw1991@gmail.com")

;; Doom exposes five (optional) variables for controlling fonts in Doom. Here
;; are the three important ones:
;;
;; + `doom-font'
;; + `doom-variable-pitch-font'
;; + `doom-big-font' -- used for `doom-big-font-mode'; use this for
;;   presentations or streaming.
;;
;; They all accept either a font-spec, font string ("Input Mono-12"), or xlfd
;; font string. You generally only need these two:
(setq doom-font                (font-spec :family "BlexMono Nerd Font Mono" :size 12)
      doom-unicode-font        (font-spec :family "BlexMono Nerd Font" :size 12)
      doom-variable-pitch-font (font-spec :family "BlexMono Nerd Font Mono" :size 13))

;; There are two ways to load a theme. Both assume the theme is installed and
;; available. You can either set `doom-theme' or manually load a theme with the
;; `load-theme' function.
(setq doom-theme 'doom-dracula)

;; If you use `org' and don't want your org files in the default location below,
;; change `org-directory'. It must be set before org loads!
(setq org-directory "~/org/")

;; This determines the style of line numbers in effect. If set to `nil', line
;; numbers are disabled. For relative line numbers, set this to `relative'.
(setq display-line-numbers-type nil)

;; uses more memory but hopefully improves font related performance
(setq inhibit-compacting-font-caches t)

;; Here are some additional functions/macros that could help you configure Doom:
;;
;; - `load!' for loading external *.el files relative to this one
;; - `use-package!' for configuring packages
;; - `after!' for running code after a package has loaded
;; - `add-load-path!' for adding directories to the `load-path', relative to
;;   this file. Emacs searches the `load-path' when you load packages with
;;   `require' or `use-package'.
;; - `map!' for binding new keys
;;
;; To get information about any of these functions/macros, move the cursor over
;; the highlighted symbol at press 'K' (non-evil users must press 'C-c c k').
;; This will open documentation for it, including demos of how they are used.
;;
;; You can also try 'gd' (or 'C-c c d') to jump to their definition and see how
;; they are implemented.

(setq mac-command-modifier      'super
      ns-command-modifier       'super
      mac-option-modifier       'meta
      ns-option-modifier        'meta
      mac-right-option-modifier 'meta
      ns-right-option-modifier  'meta)

(after! smartparens
  (sp-use-paredit-bindings))

;;(add-to-list 'exec-path "/usr/local/Cellar/kotlin-language-server/1.3.0/bin")
(add-to-list 'exec-path "/Users/callumwhite/projects/personal/kotlin-language-server/server/build/distributions/server/bin")

(use-package! protobuf-mode
  :mode "\\.proto\\'"
  :defer-incrementally t)

;; agent-shell: talk to coding agents (Claude Code etc.) over ACP.
;; Uses the Claude subscription login (`claude login`) rather than an API key.
(use-package! agent-shell
  :defer t
  :commands (agent-shell agent-shell-anthropic-start-claude-code)
  :init
  (map! :leader
        (:prefix ("o c" . "coding agent")
         :desc "Start agent shell"  "a" #'agent-shell
         :desc "Claude Code"        "c" #'agent-shell-anthropic-start-claude-code))
  :config
  (setq agent-shell-inhibit-system-sleep nil)
  (setq agent-shell-anthropic-authentication
        (agent-shell-anthropic-make-authentication :login t)))

(use-package! ai-code
  :defer t
  :commands (ai-code-menu)
  :init
  (map! :leader
        (:prefix ("o i" . "ai-code")
         :desc "AI Code menu" "m" #'ai-code-menu)
        :desc "AI Code menu" "A" #'ai-code-menu)
  :config
  (ai-code-set-backend 'claude-code)
  (setq ai-code-backends-infra-terminal-backend 'eat
        ai-code-auto-test-type 'ask-me)
  (global-auto-revert-mode 1)
  (setq auto-revert-interval 1)
  (after! magit
    (ai-code-magit-setup-transients)))

;; claudemacs: Claude Code in an `eat' terminal buffer, one session per project.
(use-package! claudemacs
  :commands (claudemacs-start-menu claudemacs-resume-menu claudemacs-transient-menu)
  :init
  (map! :leader
        (:prefix ("o m" . "claudemacs")
         :desc "Claudemacs menu"   "m" #'claudemacs-transient-menu
         :desc "Start Claude"      "a" #'claudemacs-start-menu
         :desc "Resume Claude"     "r" #'claudemacs-resume-menu))
  :config
  (setq claudemacs-m-return-is-submit t))

(after! eat
  (setq eat-term-scrollback-size 400000))

(use-package! portal
  :commands (portal-hello portal-terminal portal-render-markdown
             portal-excalidraw portal-excalidraw-scratch))

;; roost: a fleet of coding agents, each in its own worktree + tmux session.
;; Loaded eagerly so `roost-watch-mode' notices waiting agents from startup.
;; `M-x roost-doctor' checks prerequisites (tmux, python, agent CLIs).

;; Keep build-log variables out of Roost's tmux server and agent panes:
;; with CI or NO_COLOR set, Claude Code shows code blocks without highlighting.
(setenv "CI" nil)
(setenv "NO_COLOR" nil)

(use-package! roost
  :demand t
  :init
  (map! :leader :desc "Roost" "r" #'roost-dispatch)  ; C-c r
  :config
  ;; No desktop notifications: every Roost notification goes through this
  ;; function, so `ignore' drops them all. The mode-line count and
  ;; `roost-next-waiting' still show which agents are waiting.
  (setq roost-notify-function #'ignore)
  (roost-watch-mode 1))

;; M-x Machina: sidebar/board for named agents. Leader bindings (SPC o a ...)
;; and Evil motion-state keys come from its optional Doom library.
(use-package! mx-machina-doom
  :demand t)
