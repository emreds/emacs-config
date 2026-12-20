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
;; Appearance (uncomment to try; modus-operandi = light, modus-vivendi = dark)
;; (load-theme 'modus-vivendi t)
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

;; ------------------------------------------------------------
;; macOS only
;; ------------------------------------------------------------
(when (eq system-type 'darwin)
  ;; Option = Meta (M-), Command = Super (Cmd-C / Cmd-V keep working)
  (setq ns-option-modifier 'meta
        ns-command-modifier 'super)
  ;; Use the shell's PATH when launched from the Dock (so git, python etc. are found)
  (use-package exec-path-from-shell
    :config (exec-path-from-shell-initialize)))

;; ------------------------------------------------------------
;; Linux only
;; ------------------------------------------------------------
(when (eq system-type 'gnu/linux)
  ;; Linux-specific settings go here
  )

;; ------------------------------------------------------------
;; AI: gptel (uncomment the lines below when ready)
;; The API key does NOT go in this file; it lives in ~/.authinfo:
;;   machine api.anthropic.com login apikey password YOUR_KEY
;; ------------------------------------------------------------
;; (use-package gptel
;;   :config
;;   (setq gptel-backend (gptel-make-anthropic "Claude" :stream t)))

;;; init.el ends here
