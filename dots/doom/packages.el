;;; $DOOMDIR/packages.el -*- lexical-binding: t; no-byte-compile: t -*-

(package! claude-code-ide
  :recipe (:host github :repo "manzaltu/claude-code-ide.el"))
(package! spacious-padding)
(package! mixed-pitch)
(package! org-fragtog)
(package! ghostel :pin "a63db707e0d71e49eb4de95b198e288788eb92f8")
(when (modulep! :editor evil +everywhere)
  (package! evil-ghostel :pin "a63db707e0d71e49eb4de95b198e288788eb92f8"))
