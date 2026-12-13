;;; $DOOMDIR/packages.el -*- lexical-binding: t; no-byte-compile: t -*-

(package! claude-code-ide
  :recipe (:host github :repo "manzaltu/claude-code-ide.el"))
(package! agent-shell)
(package! spacious-padding)
(package! mixed-pitch)
(package! org-fragtog)
(package! ghostel :pin "5e84f96b8c157d407b4dde0e0d53cefd50af9675")
(when (modulep! :editor evil +everywhere)
  (package! evil-ghostel :pin "5e84f96b8c157d407b4dde0e0d53cefd50af9675"))
