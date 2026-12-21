;;; init.el --- Shared Emacs config for Ubuntu and macOS -*- lexical-binding: t; -*-

;; ------------------------------------------------------------
;; Package system
;; ------------------------------------------------------------
(require 'package)
(add-to-list 'package-archives '("melpa" . "https://melpa.org/packages/") t)
(package-initialize)

(require 'use-package)                 ; Built in since Emacs 29
(setq use-package-always-ensure t)     ; Install missing packages automatically

;; Keep settings saved from menus in a separate file (not tracked by git)
(setq custom-file (expand-file-name "custom.el" user-emacs-directory))
(when (file-exists-p custom-file)
  (load custom-file))

;; ------------------------------------------------------------
;; Basics (same on both systems)
;; ------------------------------------------------------------
(setq inhibit-startup-screen t)
(tool-bar-mode -1)
(column-number-mode 1)
(global-display-line-numbers-mode 1)
(setq make-backup-files nil)           ; No file~ backups
(setq ring-bell-function 'ignore)      ; No beeping
(setq native-comp-async-report-warnings-errors 'silent)  ; Hide package compiling warnings

;; Use the shell's PATH (so claude, git, python etc. are found on both systems)
(use-package exec-path-from-shell
  :if (memq window-system '(x pgtk ns mac))
  :config
  (setq exec-path-from-shell-arguments '("-l" "-i"))  ; Read .zshrc too
  (exec-path-from-shell-initialize))

;; Appearance
(load-theme 'deeper-blue t)
;; (set-face-attribute 'default nil :height 140)  ; 140 = 14pt

;; Completion and navigation
(fido-vertical-mode 1)                 ; Live completion list in the minibuffer
(global-set-key (kbd "C-x C-b") 'ibuffer)  ; Better buffer list
(setq help-window-select t)            ; Jump into help windows automatically

;; Remember things between sessions
(savehist-mode 1)                      ; Remember M-x and minibuffer history
(save-place-mode 1)                    ; Reopen files at the last cursor position
(recentf-mode 1)                       ; Track recently opened files

;; Reload files changed on disk (important when AI agents edit files)
(global-auto-revert-mode 1)

;; Disable accidental minimize
(global-unset-key (kbd "C-z"))
(global-unset-key (kbd "C-x C-z"))

;; Show available keys while typing a key combination
(use-package which-key
  :config (which-key-mode 1))

;; Visual undo history
(use-package vundo
  :bind ("C-x U" . vundo))

;; Git
(use-package magit
  :bind ("C-x g" . magit-status))

;; Notes (Org mode)
(setq org-directory "~/notes")
(setq org-startup-indented t)          ; Indent text under headings
(add-hook 'org-mode-hook 'visual-line-mode)  ; Wrap long lines nicely
(global-set-key (kbd "C-c n")          ; C-c n opens the notes file
                (lambda () (interactive) (find-file "~/notes/notlar.org")))

;; ------------------------------------------------------------
;; macOS only
;; ------------------------------------------------------------
(when (eq system-type 'darwin)
  ;; Option = Meta (M-), Command = Super (Cmd-C / Cmd-V keep working)
  (setq ns-option-modifier 'meta
        ns-command-modifier 'super))

;; ------------------------------------------------------------
;; Linux only
;; ------------------------------------------------------------
(when (eq system-type 'gnu/linux)
  ;; Linux-specific settings go here
  )

;; ------------------------------------------------------------
;; AI: Claude Code in an eat terminal (C-c C-' starts or shows it)
;; ------------------------------------------------------------
;; Terminal emulator that can draw full-screen programs like Claude Code
(use-package eat
  :hook (eat-mode . (lambda () (display-line-numbers-mode -1))))  ; No line numbers in terminals

(defvar eat-buffer-name)               ; Defined by eat; declared here so `let' can bind it

(defun my-claude ()
  "Open Claude Code in an eat terminal at the current project root.
If Claude is already running for this project, switch to it."
  (interactive)
  (require 'eat)
  (let* ((project (project-current))
         (root (if project (project-root project) default-directory))
         (name (format "*claude: %s*" (abbreviate-file-name root)))
         (buffer (get-buffer name)))
    (if (and buffer (get-buffer-process buffer))
        (pop-to-buffer-same-window buffer)
      (let ((default-directory root)
            (eat-buffer-name name))
        (eat (or (executable-find "claude") "claude") t)))))

(global-set-key (kbd "C-c C-'") #'my-claude)

;; ------------------------------------------------------------
;; AI: Claude Code in agent-shell (a normal Emacs buffer, C-c a starts it)
;; Needs the ACP adapter: npm install -g @agentclientprotocol/claude-agent-acp
;; ------------------------------------------------------------
(use-package agent-shell
  :bind ("C-c a" . agent-shell-anthropic-start-claude-code)
  :config
  ;; Use the Claude subscription login (from running `claude` once), not an API key
  (setq agent-shell-anthropic-authentication
        (agent-shell-anthropic-make-authentication :login t)))

;; ------------------------------------------------------------
;; AI: gptel (uncomment the lines below when ready)
;; The API key does NOT go in this file; it lives in ~/.authinfo:
;;   machine api.anthropic.com login apikey password YOUR_KEY
;; ------------------------------------------------------------
;; (use-package gptel
;;   :config
;;   (setq gptel-backend (gptel-make-anthropic "Claude" :stream t)))

;;; init.el ends here
