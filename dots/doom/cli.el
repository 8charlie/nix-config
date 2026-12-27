;;; $DOOMDIR/cli.el -*- lexical-binding: t; -*-

;; Only the `doom' CLI loads this file. Keep extra envvar denies here, not in
;; `doom env -d ...'. Doom saves CLI rules in a ;;;###deny cookie at the top of
;; the envvar file but only reads the first 256 bytes of it, so a long list makes
;; every later `doom sync' fail with end-of-file. `doom-env-deny' is only defined
;; once bin/doom-env loads, after this file.
(with-eval-after-load "doom-env"
  (dolist (re '(;; terminal-specific, wrong for a GUI/daemon Emacs
                "^GHOSTTY_" "^TERM_PROGRAM" "^TMUX"
                ;; set by tools that start shells (e.g. Claude Code), not at login
                "^GIT_EDITOR$" "^AI_AGENT$" "^CLAUDE"
                ;; Set by Emacs, Doom or their terminals (EMACS, EMACSLOADPATH,
                ;; EMACS_VTERM_PATH, ...). The store paths in them stop existing
                ;; after a garbage collection.
                "^EMACS"))
    (add-to-list 'doom-env-deny re)))
