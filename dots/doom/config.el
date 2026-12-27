;;; $DOOMDIR/config.el -*- lexical-binding: t; -*-

;; Helix keys, in place of evil. This loads first because it resets the leader
;; map.
(load! "+hel")

;; BlexMono matches ghostty (dots/ghostty/config). IBM Plex Sans is the
;; proportional version, so prose and inline code share the same shapes.
(setq doom-font (font-spec :family "BlexMono Nerd Font" :size 11.0)
      doom-variable-pitch-font (font-spec :family "IBM Plex Sans" :size 11.0)
      ;; `SPC t b' (big-font-mode), for presenting or screen sharing
      doom-big-font (font-spec :family "BlexMono Nerd Font" :size 16.0))

;; prose in IBM Plex Sans; code blocks, tables and markup stay monospaced
(add-hook! (org-mode markdown-mode) #'mixed-pitch-mode)

(setq doom-theme 'doom-gruvbox
      ;; relative line numbers, as in neovim
      display-line-numbers-type 'relative)

;; The height is slightly more than the default. The bar is the strip that marks
;; the active window.
(setq doom-modeline-height 28
      doom-modeline-bar-width 4)

;; Use ghostty's 12px window padding around the frame edge and between splits.
;; The mode-line box is thin because doom-modeline already sets a height. Keys
;; left out use spacious-padding's defaults.
(use-package! spacious-padding
  :config
  (setq spacious-padding-widths
        '(:internal-border-width 12
          :right-divider-width 12
          :mode-line-width 1
          :header-line-width 4
          :fringe-width 8))
  (spacious-padding-mode 1))

;; Always list the workspaces along the top of the frame. Doom only shows them in
;; the echo area after switching. This uses the built-in tab bar, with workspaces
;; in place of its own tabs. Click one to switch to it.
(defun +workspaces-tab-bar-format ()
  "Return a tab bar item for each workspace, highlighting the current one."
  (when (bound-and-true-p persp-mode)
    (let ((current (+workspace-current-name)))
      (append
       (seq-map-indexed
        (lambda (name i)
          `(,(intern (format "workspace-%d" i))
            menu-item
            ,(propertize (format " %d %s " (1+ i) name)
                         'face (if (equal name current)
                                   '+workspace-tab-selected-face
                                 '+workspace-tab-face))
            ,(cmd! (+workspace-switch name))
            :help ,(format "Switch to workspace %s" name)))
        (+workspace-list-names))
       ;; the last item's background fills the rest of the bar
       `((workspace-end menu-item ,(propertize " " 'face 'default) ignore))))))

(after! persp-mode
  (setq tab-bar-format '(+workspaces-tab-bar-format))
  ;; renaming or killing a workspace doesn't redraw the bar by itself
  (add-hook! 'persp-names-cache-changed-functions
    (defun +workspaces-redraw-tab-bar-h (&rest _)
      (force-mode-line-update t)))
  (tab-bar-mode 1))

(setq org-directory "~/org/")

;; Render inline LaTeX when an org file opens. org-fragtog shows the source while
;; the cursor is inside a fragment and renders it again afterwards.
(after! org
  (setq org-startup-with-latex-preview t
        ;; SVG stays crisp at any scale, unlike the default dvipng
        org-preview-latex-default-process 'dvisvgm)
  (plist-put org-format-latex-options :scale 1.5))

(add-hook 'org-mode-hook #'org-fragtog-mode)

;; fish isn't POSIX, which breaks Emacs packages that run shell commands
;; (diff-hl, TRAMP, ...). Run those through bash. Terminals still use fish.
(setq shell-file-name (executable-find "bash"))
(setq-default ghostel-shell (executable-find "fish")
              explicit-shell-file-name (executable-find "fish"))

;; Programs Emacs starts itself (agent-shell, compile, ...) skip the ghostel
;; block in fish's config, so set their EDITOR to this Emacs too. `C-x #'
;; finishes the edit.
(setenv "EDITOR" "emacsclient")
(setenv "VISUAL" "emacsclient")

;; Nix builds ghostel's native module from source in
;; modules/common/doom-emacs.nix and links it into ~/.local/share/ghostel/. In
;; straight's build tree, a `doom sync' or upgrade could delete it while Emacs
;; has it loaded. Set this before ghostel loads, because that is when it loads
;; the module.
(setq ghostel-module-directory (expand-file-name "~/.local/share/ghostel/")
      ghostel-module-auto-install nil)

(after! ghostel
  (setq ghostel-timer-delay 0.01               ; 10ms redraw batching (default ~33ms)
        ghostel-kill-buffer-on-exit t          ; `exit' / C-d closes the buffer cleanly
        ghostel-max-scrollback (* 10 1024 1024)) ; 10 MiB (ghostel measures bytes, not lines)

  ;; make emacsclient work inside ghostel even when Emacs isn't a daemon (macOS)
  (require 'server)
  (unless (server-running-p)
    (server-start)))

;; British English spell checking in text modes (markdown, latex, org, ...), as
;; in the neovim ftplugins. `z=' corrects, `zg' adds a word, `]s' / `[s' jump.
(setq ispell-dictionary "en_GB")
;; Use British grammar for LanguageTool (`M-x langtool-check') too. The
;; :checkers grammar module defaults to en-US.
(setq langtool-default-language "en-GB")
;; Don't flag citation and cross-reference keys. Flyspell's default only skips
;; the argument of \cite*, \ref, \eqref and \label. This skips any command
;; ending in cite or ref (\autocite, \textcite, \cref, \autoref, ...) and allows
;; several [optional] args before the {key}.
(after! flyspell
  (setq flyspell-tex-command-regexp
        "\\(\\(begin\\|end\\)[ \t]*{\\|\\([a-zA-Z]*\\(cite\\|ref\\)[a-zA-Z*]*\\|label\\|usepackage\\|documentclass\\)[ \t]*\\(\\[[^]]*\\]\\)*{[^{}]*\\)"))


;;
;;; References

;; Zotero (with Better BibTeX) exports the dissertation collection to this .bib
;; file automatically, so fix entries in Zotero, never in the file. citar finds
;; the PDFs through the `file' field Zotero writes. This is set at top level, not
;; in `after! citar', because org-cite can load first. Doom's :tools biblio
;; copies the value into org-cite's global bibliography at that point.
(setq citar-bibliography '("~/Documents/work/dissertation/references.bib")
      ;; one org file per source, named by citation key (`SPC n b' opens it)
      citar-notes-paths '("~/Documents/work/dissertation/notes"))

;; `SPC m @' inserts a citation, prompting for \autocite, \textcite, ... Org mode
;; uses the same key for `org-cite-insert'.
(map! :after latex
      :map LaTeX-mode-map
      :localleader
      :desc "Insert citation" "@" #'citar-insert-citation)


;;
;;; LaTeX

;; `SPC m l' toggles continuous compilation, like vimtex's `\ll'. latexmk -pvc
;; rebuilds on every save, running biber when needed. Its errors and warnings
;; show inline through flymake. texlab's diagnostics go through flycheck, so
;; nothing shows twice. Open the PDF once with `SPC m v' and it reloads after
;; each build.
(map! :after latex
      :map LaTeX-mode-map
      :localleader
      :desc "Compile on save" "l" #'auctex-cont-latexmk-toggle)

;; `SPC m v' opens the PDF in Emacs (pdf-tools). Doom would otherwise use zathura
;; whenever it is installed. SyncTeX works both ways. `SPC m v' jumps to the
;; cursor's position in the PDF, and C-click or double-click there jumps back.
(setq +latex-viewers '(pdf-tools))

;; Doom only reverts a buffer when you switch to it or save, but latexmk finishes
;; after the save. Poll PDFs instead, so they reload within a second of each
;; build. The interval only applies to buffers with `auto-revert-mode'.
(add-hook 'pdf-view-mode-hook #'auto-revert-mode)
(setq auto-revert-interval 1)

;; Recolor PDFs to match the theme. White becomes the background, black the
;; foreground, and colored ink the theme's accents. Pages that are already dark
;; don't change. `zm' toggles it.
(add-hook 'pdf-view-mode-hook #'pdf-view-midnight-minor-mode)

;; This sends the accents to epdfinfo as :render/palette, which only the patched
;; build in modules/common/doom-emacs.nix accepts. An unpatched build returns an
;; error, so this retries without the palette and PDFs keep their own hues.
(defadvice! +pdf-theme-palette-a (fn &rest args)
  :around #'pdf-info-setoptions
  (let* ((args (copy-sequence args))
         (usecolors (cdr (memq :render/usecolors args))))
    ;; When the theme changes, Doom passes t. `pdf-info-setoptions' would send
    ;; that as 0, which turns recoloring off. Drop this once Doom passes a
    ;; number.
    (when (eq (car usecolors) t)
      (setcar usecolors (if pdf-view-midnight-invert 2 1)))
    (if (not (eql (car usecolors) 2))
        (apply fn args)
      (let ((accents (mapcar #'doom-color
                             '(red orange yellow green cyan blue violet))))
        (condition-case nil
            (apply fn (append args
                              (list :render/palette
                                    (if (memq nil accents)
                                        ""
                                      (string-join accents " ")))))
          (error (apply fn args)))))))


;;
;;; Formatting

;; Format on save with the same tools as conform.nvim. Apheleia already uses
;; rustfmt for Rust and clang-format for C, so only Python and Nix are set here.
(after! apheleia
  (set-formatter! 'ruff :modes '(python-mode python-ts-mode))
  (set-formatter! 'alejandra '("alejandra" "--quiet" "-")
    :modes '(nix-mode nix-ts-mode)))


;;
;;; LSP

;; basedpyright's default "recommended" mode warns on almost every variable
;; (reportAny, reportUnknown*). The key has to be the dotted name, because
;; basedpyright asks for the section "basedpyright.analysis" and Eglot only
;; matches whole section names. The nested `(:basedpyright (:analysis ...))' form
;; never reaches the server, and nothing reports an error.
;;
;; reportPrivateImportUsage is off because it flags most torch calls (t.arange,
;; t.ones, ...) as "not exported from module torch". torch ships py.typed, so
;; only names in a statically readable `__all__' count as public, but it adds
;; most of its API to `__all__' in a loop at runtime.
(setq-default eglot-workspace-configuration
              '(:basedpyright.analysis
                (:typeCheckingMode "standard"
                 :diagnosticSeverityOverrides (:reportPrivateImportUsage "none"))))


;;
;;; Claude Code

;; agent-shell talks to Claude over ACP, so the conversation is an ordinary buffer
;; rather than a terminal. `SPC o c' starts or toggles this project's shell and
;; sends it the region. `SPC u SPC o c' starts another shell. `SPC o g' starts an
;; Antigravity (Gemini) shell.
(use-package! agent-shell
  :defer t
  :init
  (setq agent-shell-preferred-agent-config 'claude-code
        ;; show a resumed chat in full; the default shows only its title
        agent-shell-session-restore-verbosity 'full
        agent-shell-display-action
        '((display-buffer-reuse-window display-buffer-in-direction)
          (direction . right)
          (window-width . 90))
        ;; open files in another window, so the conversation stays in view
        agent-shell-file-display-action
        '((display-buffer-reuse-window display-buffer-use-some-window)
          (inhibit-same-window . t)))
  (map! :leader
        :desc "Agent shell" "o c" #'agent-shell
        :desc "Antigravity shell" "o g" #'agent-shell-antigravity-start-agent))


;;
;;; Keybinds

;; Outside a project root, Doom's `SPC f F' uses project.el, which blocks Emacs
;; on a `find -L' of the whole tree. From ~, where the dashboard starts, that
;; never finishes, because every wine prefix has a `z:' symlink to /. fd runs in
;; the background, searches as you type and doesn't follow symlinks.
(map! :leader
      :desc "Find file from here" "f F"
      (cmd! (+vertico/consult-fd-or-find default-directory)))

;; Smooth scrolling for the mouse wheel. Doom's :ui smooth-scroll uses
;; ultra-scroll, which doesn't interpolate wheel mice; the built-in mode does.
(setq pixel-scroll-precision-interpolation-factor 1.0) ; distance per notch
(pixel-scroll-precision-mode 1)
;; leave PageUp / PageDown to the buffer's own bindings (terminals, ...)
(define-key pixel-scroll-precision-mode-map [prior] nil)
(define-key pixel-scroll-precision-mode-map [next] nil)
