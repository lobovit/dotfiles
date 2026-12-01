;;; c.el --- C/C++ com c-ts-mode (built-in) e eglot/clangd -*- lexical-binding: t; -*-

(require 'cl-lib)
(require 'subr-x)

(defun my/c--cmake-p ()
  "Non-nil if default-directory belongs to a CMake project."
  (and (locate-dominating-file default-directory "CMakeLists.txt") t))

(defun my/c--single-file-cmd (run)
  "Compile the current file with gcc/clang; RUN also executes it.
Returns nil if the buffer is not visiting a compilable file."
  (let ((file (buffer-file-name)))
    (when (and file (file-exists-p file))
      (let* ((cxx (member (file-name-extension file)
                          '("cpp" "cc" "cxx" "c++")))
             (cc (or (and (not cxx) (executable-find "gcc"))
                     (and (not cxx) (executable-find "clang"))
                     (and cxx (executable-find "g++"))
                     (and cxx (executable-find "clang++"))
                     "gcc"))
             (exe (concat (file-name-base file) ".exe"))
             (cmd (format "%s -g -o %s %s"
                          cc
                          (shell-quote-argument exe)
                          (shell-quote-argument (file-name-nondirectory file)))))
        (concat cmd (and run (format " && %s"
                                     (shell-quote-argument exe))))))))

(defun my/c-build ()
  "Build the C/C++ project: CMake if present, else the current file."
  (interactive)
  (cond
   ((my/c--cmake-p)
    (compile "cmake --build build || (cmake -S . -B build && cmake --build build)"))
   (t
    (let ((cmd (my/c--single-file-cmd nil)))
      (if cmd (compile cmd)
          (message "c-build: sem CMakeLists.txt nem arquivo C/C++ no buffer"))))))

(defun my/c-run ()
  "Run the current C/C++ code: CMake project if present, else single file."
  (interactive)
  (cond
   ((my/c--cmake-p)
    (compile (concat "cmake --build build || (cmake -S . -B build && cmake --build build)"
                     " && (build\\main.exe || build\\Debug\\main.exe)")))
   (t
    (let ((cmd (my/c--single-file-cmd t)))
      (if cmd (compile cmd)
          (message "c-run: sem CMakeLists.txt nem arquivo C/C++ no buffer"))))))

(defun my/c-format-buffer ()
  "Format current buffer with clang-format."
  (interactive)
  (when (executable-find "clang-format")
    (shell-command-on-region
     (point-min) (point-max) "clang-format" nil t)))

(defun my/c-mode-hook ()
  "Configure C/C++ buffers: indent, keys, save hooks."
  (setq-local c-basic-offset 4)
  (setq-local tab-width 4)
  (setq-local indent-tabs-mode nil)
  (local-set-key (kbd "C-c C-b") #'my/c-build)
  (local-set-key (kbd "C-c C-r") #'my/c-run)
  (when (executable-find "clang-format")
    (add-hook 'before-save-hook #'my/c-format-buffer nil t)))

(dolist (hook '(c-ts-mode-hook c++-ts-mode-hook))
  (add-hook hook #'my/c-mode-hook))

;; ── Eglot (built-in) ───────────────────────────────────────────────
;; clangd instalado via winget em D:/softwares/LLVM/bin (ver init.el).
;; Habilita eglot sempre; se clangd estiver ausente o Emacs avisa apenas
;; ao abrir um buffer C, em vez de silenciosamente não ativar o LSP.
(with-eval-after-load 'eglot
  (add-to-list 'eglot-server-programs '(c-ts-mode . ("clangd")))
  (add-to-list 'eglot-server-programs '(c++-ts-mode . ("clangd")))
  (add-to-list 'eglot-server-programs '(c-mode . ("clangd")))
  (add-to-list 'eglot-server-programs '(c++-mode . ("clangd"))))

(add-hook 'c-ts-mode-hook #'eglot-ensure)
(add-hook 'c++-ts-mode-hook #'eglot-ensure)

;; ── Clang-format config ────────────────────────────────────────────
(with-eval-after-load 'cc-mode
  (setq-default c-default-style "linux"))

(provide 'c)
;;; c.el ends here
