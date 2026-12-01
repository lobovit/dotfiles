;;; ghostel.el --- Terminal emulator powered by libghostty-vt -*- lexical-binding: t; -*-

(setopt ghostel-module-directory
        (expand-file-name "ghostel" user-emacs-directory))

(require 'ghostel)

(setopt ghostel-shell "powershell.exe")

(provide 'ghostel)
;;; ghostel.el ends here
