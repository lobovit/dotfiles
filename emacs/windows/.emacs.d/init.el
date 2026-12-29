;;; init.el --- Configuracao Emacs Solo (100% built-in) -*- lexical-binding: t; -*-

;;; Commentary:
;; Configuracao pessoal do Emacs seguindo a filosofia Emacs Solo:
;; zero pacotes externos. Tudo built-in ou codigo proprio em lisp/.

;;; Code:

;; ── Performance ────────────────────────────────────────────────────
(setq gc-cons-threshold most-positive-fixnum
      gc-cons-percentage 0.6)
(add-hook 'emacs-startup-hook
          (lambda ()
            (setq gc-cons-threshold 80000000
                  gc-cons-percentage 0.1)))

;; ── Toolchain C em D:\softwares\ (winget --location) ───────────────
;; Garante que Emacs encontra clangd, gcc/cc, cmake, ninja e git mesmo
;; sem reiniciar o Windows após o winget install.
(dolist (dir '("D:/softwares/LLVM/bin"
               "D:/softwares/CMake/bin"
               "D:/softwares/Ninja"
               "D:/softwares/WinLibs/mingw64/bin"
               "D:/softwares/make"
               "D:/softwares/msys64/mingw64/bin"
               "D:/softwares/ripgrep"))
  (when (file-directory-p dir)
    (add-to-list 'exec-path dir)
    (unless (string-match-p (regexp-quote dir) (or (getenv "PATH") ""))
      (setenv "PATH" (concat dir ";" (getenv "PATH"))))))

;; ── Encoding ───────────────────────────────────────────────────────
(prefer-coding-system 'utf-8)
(set-default-coding-systems 'utf-8)
(set-terminal-coding-system 'utf-8)
(set-keyboard-coding-system 'utf-8)
(set-file-name-coding-system 'utf-8-unix)
(modify-coding-system-alist 'process "*" 'utf-8)

;; ── Package system (GNU ELPA + MELPA) ─────────────────────────────
(require 'package)
(add-to-list 'package-archives '("gnu" . "https://elpa.gnu.org/packages/"))
(add-to-list 'package-archives '("melpa" . "https://melpa.org/packages/"))
(setq package-install-upgrade-built-in t)
(package-initialize)
(unless package-archive-contents
  (package-refresh-contents))
(dolist (p '(consult vertico orderless org-modern ghostel markdown-mode
               kotlin-ts-mode flycheck doom-themes powershell treemacs
               nerd-icons emmet-mode))
  (unless (package-installed-p p)
    (package-install p)))

;; hacker-typer: fork local (cenas hacker-typer-scene:), fora do MELPA.
(add-to-list 'load-path "D:/projects/emacs-hacker-typer")
(require 'hacker-typer)
;; Um caractere por tecla (default insere 3–6).
(setq hacker-typer-type-rate 1)

;; ── Load Modules ───────────────────────────────────────────────────
(defvar my/lisp-dir (expand-file-name "lisp" user-emacs-directory))

(defun my/load (file)
  "Load a config FILE from lisp/ directory."
  (load (expand-file-name file my/lisp-dir) nil 'nomessage))

(require 'consult)
(setq consult-ripgrep-args
      "rg --null --color=never --no-heading --line-number --smart-case --max-columns=1000")
(add-hook 'completion-list-mode-hook #'consult-preview-at-point-mode)

(require 'vertico)
(require 'orderless)

(my/load "editor")
(my/load "ace-window")
(my/load "hl-todo")
(my/load "ui")
(my/load "dashboard")
;; Only show the dashboard when Emacs starts without file arguments,
;; so `runemacs arquivo.org' opens just the file.
(setq initial-buffer-choice
      (unless (my/dashboard--cmdline-file-p) #'my/dashboard-refresh))
(my/load "completion")
(my/load "lint")
(my/load "windows")
(my/load "treesitter")
(my/load "langs/go")
(my/load "langs/c")
(my/load "langs/html")
(my/load "langs/ts")
(my/load "langs/json")
(my/load "langs/yaml")
(my/load "langs/csharp")
(my/load "langs/markdown")
(my/load "langs/kotlin")
(my/load "langs/powershell")
(my/load "langs/docker")
(my/load "langs/org")
(my/load "tools/git")
(my/load "tools/eshell")
(my/load "tools/ghostel")

(my/load "leader")

(provide 'init)
;;; init.el ends here
(custom-set-variables
 ;; custom-set-variables was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 '(package-selected-packages nil))
(custom-set-faces
 ;; custom-set-faces was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 )
(put 'upcase-region 'disabled nil)
