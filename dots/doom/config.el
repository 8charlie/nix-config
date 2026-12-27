;;; $DOOMDIR/config.el -*- lexical-binding: t; -*-

;; BlexMono matches ghostty (dots/ghostty/config); IBM Plex Sans is its
;; proportional sibling so prose and inline code share the same shapes.
(setq doom-font (font-spec :family "BlexMono Nerd Font" :size 11.0)
      doom-variable-pitch-font (font-spec :family "IBM Plex Sans" :size 11.0)
      ;; `SPC t b' (big-font-mode), for presenting or screen sharing
      doom-big-font (font-spec :family "BlexMono Nerd Font" :size 16.0))

;; prose in IBM Plex Sans; code blocks, tables and markup stay monospaced
(add-hook! (org-mode markdown-mode) #'mixed-pitch-mode)

(setq doom-theme 'doom-gruvbox
      ;; relative line numbers, as in neovim
      display-line-numbers-type 'relative)

;; a slightly taller modeline; the bar is the strip marking the active window
(setq doom-modeline-height 28
      doom-modeline-bar-width 4)

;; ghostty's 12px window padding: around the frame edge and between splits.
;; The mode-line box is kept thin because doom-modeline already sets a height.
;; Keys left out fall back to spacious-padding's defaults.
(use-package! spacious-padding
  :config
  (setq spacious-padding-widths
        '(:internal-border-width 12
          :right-divider-width 12
          :mode-line-width 1
          :header-line-width 4
          :fringe-width 8))
  (spacious-padding-mode 1))

;; Always list the workspaces along the top of the frame, rather than only in the
;; echo area after switching. This is the built-in tab bar showing workspaces in
;; place of its own tabs; click one to switch to it.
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

;; render inline LaTeX in org files on open; org-fragtog shows the source while
;; the cursor is inside a fragment and re-renders it on leaving
(after! org
  (setq org-startup-with-latex-preview t
        ;; SVG stays crisp at any scale, unlike the default dvipng
        org-preview-latex-default-process 'dvisvgm)
  (plist-put org-format-latex-options :scale 1.5))

(add-hook 'org-mode-hook #'org-fragtog-mode)

;; fish isn't POSIX, which trips up Emacs utilities that run shell commands
;; (diff-hl, TRAMP, ...), so run those through bash; terminals still get fish
(setq shell-file-name (executable-find "bash"))
(setq-default ghostel-shell (executable-find "fish")
              explicit-shell-file-name (executable-find "fish"))

;; Programs Emacs starts itself (agent-shell, compile, ...) skip fish's
;; ghostel block, so point their EDITOR at this Emacs too; `:wq' (or `C-x #')
;; hands the text back.
(setenv "EDITOR" "emacsclient")
(setenv "VISUAL" "emacsclient")

;; ghostel's native module is built from source by Nix in
;; modules/common/doom-emacs.nix and linked into ~/.local/share/ghostel/ (out
;; of straight's build tree, which a `doom sync' or upgrade can wipe while
;; Emacs has it loaded). Set before ghostel loads, since that's when it loads
;; the module.
(setq ghostel-module-directory (expand-file-name "~/.local/share/ghostel/")
      ghostel-module-auto-install nil)

(after! ghostel
  (setq ghostel-timer-delay 0.01               ; 10ms redraw batching (default ~33ms)
        ghostel-kill-buffer-on-exit t          ; `exit' / C-d closes the buffer cleanly
        ghostel-max-scrollback (* 10 1024 1024)) ; 10 MiB (ghostel measures bytes, not lines)

  ;; ensure emacsclient works from inside ghostel (e.g. EDITOR=emacsclient on macOS)
  (require 'server)
  (unless (server-running-p)
    (server-start)))

;; Esc goes to whatever program you're typing into, as in ghostty (Claude
;; Code, yazi, less, nvim, ...), except at an idle shell prompt, where evil is
;; the vi mode (fish turns its own off in ghostel) and Esc enters normal state.
;; `C-g' enters normal state anywhere; `i' / `a' go back in. `C-c C-r'
;; overrides one buffer.
(after! evil-ghostel
  (setq evil-ghostel-escape 'terminal))

(defun +ghostel-shell-at-prompt-p ()
  "Non-nil if this terminal is a shell at its prompt, with nothing running."
  (and (bound-and-true-p ghostel--pid)
       (member (alist-get 'comm (process-attributes ghostel--pid))
               '("fish" "bash" "zsh" "sh"))
       (not (ghostel-command-running-p))))

(defadvice! +ghostel-escape-at-shell-prompt-a (fn)
  "Make Esc enter normal state at an idle shell prompt; see above."
  :around #'evil-ghostel--escape
  (let ((evil-ghostel--escape-mode
         (if (and (eq evil-ghostel--escape-mode 'terminal)
                  (+ghostel-shell-at-prompt-p))
             'evil
           evil-ghostel--escape-mode)))
    (funcall fn)))

;; A fullscreen program (Claude Code, less, ...) keeps its history to itself, so
;; in normal state have C-u / C-d page the program rather than the buffer.
(map! :after evil-ghostel
      :map evil-ghostel-mode-map
      :n "C-u" (cmds! (ghostel-alt-screen-p) (cmd! (ghostel-send-key "prior")))
      :n "C-d" (cmds! (ghostel-alt-screen-p) (cmd! (ghostel-send-key "next"))))

;; British English spell checking in text modes (markdown, latex, org, ...), as
;; in the neovim ftplugins. `z=' corrects, `zg' adds a word, `]s' / `[s' jump.
(setq ispell-dictionary "en_GB")
;; and British grammar for LanguageTool (`M-x langtool-check'); the
;; :checkers grammar module defaults to en-US
(setq langtool-default-language "en-GB")
;; don't flag citation / cross-reference keys. Flyspell's default only skips
;; the argument of \cite*, \ref, \eqref and \label; widen it to any command
;; ending in cite or ref (biblatex's \autocite / \textcite, cleveref's \cref,
;; \autoref, ...), allowing several [optional] args before the {key}
(after! flyspell
  (setq flyspell-tex-command-regexp
        "\\(\\(begin\\|end\\)[ \t]*{\\|\\([a-zA-Z]*\\(cite\\|ref\\)[a-zA-Z*]*\\|label\\|usepackage\\|documentclass\\)[ \t]*\\(\\[[^]]*\\]\\)*{[^{}]*\\)"))


;;
;;; References

;; Zotero (with Better BibTeX) keeps this file up to date via an auto-export of
;; the dissertation collection, so fix entries in Zotero, never here. The PDFs
;; are found through the `file' field it writes. Set at top level rather than
;; in `after! citar': Doom's :tools biblio copies it into org-cite's global
;; bibliography when org-cite loads, which can come first.
(setq citar-bibliography '("~/Documents/work/dissertation/references.bib")
      ;; one org file per source, named by citation key (`SPC n b' opens it)
      citar-notes-paths '("~/Documents/work/dissertation/notes"))

;; `SPC m @' inserts a citation, prompting for \autocite, \textcite, ...; the
;; same key org-mode uses for `org-cite-insert'
(map! :after latex
      :map LaTeX-mode-map
      :localleader
      :desc "Insert citation" "@" #'citar-insert-citation)


;;
;;; LaTeX

;; `SPC m l' toggles continuous compilation, like vimtex's `\ll': latexmk -pvc
;; rebuilds (running biber when needed) every time a file is saved, and its
;; errors and warnings show inline through flymake. texlab's diagnostics stay
;; with flycheck, so the two don't double up. Open the PDF once with `SPC m v'
;; (in pdf-tools, below); it reloads after each build.
(map! :after latex
      :map LaTeX-mode-map
      :localleader
      :desc "Compile on save" "l" #'auctex-cont-latexmk-toggle)

;; `SPC m v' opens the PDF in Emacs (pdf-tools) rather than zathura, which Doom
;; prefers whenever it's installed. SyncTeX works both ways: `SPC m v' jumps to
;; the cursor's spot, and C-click or double-click in the PDF jumps back.
(setq +latex-viewers '(pdf-tools))

;; Doom only reverts a buffer when you switch to it or save, and latexmk
;; finishes after the save, so poll PDFs instead: they reload within a second
;; of each build. The interval only applies to buffers with `auto-revert-mode'.
(add-hook 'pdf-view-mode-hook #'auto-revert-mode)
(setq auto-revert-interval 1)

;; Recolor PDFs to the theme: white becomes the background, black the
;; foreground, and colored ink the theme's accents. Pages that are already
;; dark are left alone. `zm' toggles it.
(add-hook 'pdf-view-mode-hook #'pdf-view-midnight-minor-mode)

;; The accents go to epdfinfo as :render/palette, which only the patched build
;; in modules/common/doom-emacs.nix knows; an unpatched one rejects it, so this
;; retries without and PDFs keep their own hues.
(defadvice! +pdf-theme-palette-a (fn &rest args)
  :around #'pdf-info-setoptions
  (let* ((args (copy-sequence args))
         (usecolors (cdr (memq :render/usecolors args))))
    ;; Doom's theme-change refresh passes t, which `pdf-info-setoptions' would
    ;; send as 0 and so turn recoloring off, until Doom passes a number.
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

;; Format on save with the same tools conform.nvim uses. Rust (rustfmt) and C
;; (clang-format) are already Apheleia's defaults; Python and Nix are not.
(after! apheleia
  (set-formatter! 'ruff :modes '(python-mode python-ts-mode))
  (set-formatter! 'alejandra '("alejandra" "--quiet" "-")
    :modes '(nix-mode nix-ts-mode)))


;;
;;; LSP

;; basedpyright's default "recommended" mode is too strict: it warns on almost
;; every variable (reportAny, reportUnknown*). basedpyright asks Eglot for the
;; section "basedpyright.analysis", and Eglot matches section names whole rather
;; than walking nested plists, so the key has to be the dotted name; the nested
;; `(:basedpyright (:analysis ...))' form silently never reaches the server.
;;
;; reportPrivateImportUsage is off because of torch: it ships py.typed, so only
;; names in a statically readable `__all__' count as public, but most of its API
;; (t.arange, t.ones, t.float64, ...) is added to `__all__' in a runtime loop,
;; and every such call was flagged as "not exported from module torch".
(setq-default eglot-workspace-configuration
              '(:basedpyright.analysis
                (:typeCheckingMode "standard"
                 :diagnosticSeverityOverrides (:reportPrivateImportUsage "none"))))


;;
;;; Claude Code

;; agent-shell talks to Claude over ACP, so the conversation is an ordinary buffer
;; rather than a terminal. `SPC o c' starts or toggles this project's shell,
;; taking the region along; `SPC u SPC o c' starts another. `SPC o g' starts an
;; Antigravity (Gemini) shell instead.
(use-package! agent-shell
  :defer t
  :init
  (setq agent-shell-preferred-agent-config 'claude-code
        ;; replay a resumed chat in full; the default shows only its title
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
        :desc "Antigravity shell" "o g" #'agent-shell-antigravity-start-agent)
  :config
  ;; Let the diff review's own keys (y, n, p, q, RET) through evil. Its `q' kills
  ;; the buffer, which is what prompts to accept or reject; evil-collection's
  ;; diff-mode keys would only bury it.
  (evil-make-overriding-map agent-shell-diff-mode-map 'normal)
  (add-hook! 'agent-shell-diff-mode-hook (evil-collection-diff-mode -1)))


;;
;;; Keybinds

;; Outside a project root, Doom's `SPC f F' falls back to project.el, which
;; blocks Emacs on a `find -L' of the whole tree. From ~ (the dashboard) that
;; follows every wine prefix's `z: -> /' symlink and never finishes. fd runs
;; async, searches as you type and doesn't follow symlinks.
(map! :leader
      :desc "Find file from here" "f F"
      (cmd! (+vertico/consult-fd-or-find default-directory)))

;; evil-markdown and evil-org take gj/gk for heading/element navigation; give
;; them back to visual-line movement, as in vim
(map! :after evil-markdown
      :map evil-markdown-mode-map
      :nv "gj" #'evil-next-visual-line
      :nv "gk" #'evil-previous-visual-line)
(map! :after evil-org
      :map evil-org-mode-map
      :nv "gj" #'evil-next-visual-line
      :nv "gk" #'evil-previous-visual-line)

;; Smooth scrolling for the mouse wheel. Doom's :ui smooth-scroll uses
;; ultra-scroll, which doesn't interpolate wheel mice; the built-in mode does.
(setq pixel-scroll-precision-interpolation-factor 1.0) ; distance per notch
(pixel-scroll-precision-mode 1)
;; leave PageUp / PageDown to the buffer's own bindings (terminals, ...)
(define-key pixel-scroll-precision-mode-map [prior] nil)
(define-key pixel-scroll-precision-mode-map [next] nil)

;; centre the screen after a half-page scroll, as in neovim
(defun +scroll-down-centred (&optional count)
  "Scroll down half a page (or COUNT lines), then centre the cursor line."
  (interactive "P")
  (evil-scroll-down count)
  (evil-scroll-line-to-center nil))
(defun +scroll-up-centred (&optional count)
  "Scroll up half a page (or COUNT lines), then centre the cursor line."
  (interactive "P")
  (evil-scroll-up count)
  (evil-scroll-line-to-center nil))
(map! :n "C-d" #'+scroll-down-centred
      :n "C-u" #'+scroll-up-centred)

;; switch between windows, as in neovim; costs `,' (reverse f/t repeat) there too
(map! :n ",h" #'evil-window-left
      :n ",j" #'evil-window-down
      :n ",k" #'evil-window-up
      :n ",l" #'evil-window-right)

;; window commands from insert state too; costs C-w's delete-word (C-<backspace> still does it)
(map! :i "C-w" #'evil-window-map)
