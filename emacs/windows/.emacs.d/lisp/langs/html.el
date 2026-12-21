;;; html.el --- HTML5 com html-ts-mode e emmet -*- lexical-binding: t; -*-

;; html-ts-mode (built-in) já registrado em treesitter.el (\\.html?\\').
;; Highlighting de <script>/<style> usa as gramáticas js/css (instaladas).

;; ── Emmet (MELPA) — abreviações HTML5/CSS ──────────────────────────
;; Ex.: digite `div>ul>li.item*3` e C-j → estrutura HTML completa.
;; C-u C-j abre o preview antes de inserir; C-M-</C-M-› navega os pontos.

(defun my/emmet-expand-line ()
  "Expande a abreviação emmet da linha; sem abreviação, nova linha indentada."
  (interactive)
  (if (emmet-expr-on-line)
      (emmet-expand-line nil)
    (newline-and-indent)))

(with-eval-after-load 'emmet-mode
  ;; Sobrepõe o C-j do emmet (que seria no-op sem abreviação).
  (define-key emmet-mode-keymap (kbd "C-j") #'my/emmet-expand-line)
  (setopt emmet-indentation 2))

(defun my/html-mode-hook ()
  "Ajustes de buffers HTML5."
  (setq-local indent-tabs-mode nil)
  (setq-local tab-width 2))

(add-hook 'html-ts-mode-hook #'my/html-mode-hook)
(add-hook 'html-ts-mode-hook #'emmet-mode)
(add-hook 'css-ts-mode-hook #'emmet-mode)

(provide 'html)
;;; html.el ends here
