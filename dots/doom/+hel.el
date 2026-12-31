;;; $DOOMDIR/+hel.el -*- lexical-binding: t; -*-

;; Helix keys, from hel (https://github.com/helheim-emacs/hel), in place of
;; Doom's :editor evil. You select first, then act. `x d' deletes a line, `mip s'
;; puts a cursor on every match in the paragraph, and `,' goes back to one cursor.

(use-package! hel
  :hook (doom-after-init . hel-mode)
  :init
  (setq hel-want-C-hjkl-keys nil         ; keep `C-h' for help
        hel-want-zz-scroll-to-center t
        ;; block in normal state and bar in insert, as in vim; hel swaps them
        hel-normal-state-cursor-type 'box
        hel-insert-state-cursor-type 'bar
        ;; Scroll keys jump instead of animating. Not 0, because hel divides by it.
        hel-scroll-page-duration 1e-9
        hel-scroll-half-page-duration 1e-9
        hel-scroll-line-duration 1e-9
        hel-scroll-frame-rate 1000           ; full pages take two steps; don't wait between
        hel-whitelist-file (file-name-concat doom-profile-data-dir "hel-multiple-cursors")))


;;
;;; Leader

;; Without evil, Doom puts a different leader layout on `C-c'. Load the usual
;; `SPC' one instead. `M-SPC' opens it while typing, and `SPC m' is the
;; localleader.
(unless (doom-context-p 'reload)
  (setcdr doom-leader-map nil)
  (setq doom-leader-alt-key "M-SPC"
        doom-localleader-alt-key "M-SPC m")
  (load! "+evil-bindings" (doom-module-expand-path '(:config . default))))

(map! :leader
      :desc "Actions" "a" #'embark-act
      :desc "window"  "w" 'hel-window-map)

;; That layout still names evil commands, so remap them to commands that work
;; without evil.
(defun +hel/last-buffer ()
  "Switch to the buffer last shown in this window."
  (interactive)
  (switch-to-buffer nil))
(defun +hel/save-all ()
  "Save every modified file without asking."
  (interactive)
  (save-some-buffers t))
(defun +hel/new-buffer ()
  "Switch to a new, empty buffer."
  (interactive)
  (switch-to-buffer (generate-new-buffer "*new*"))
  (funcall (default-value 'major-mode)))
(map! [remap evil-switch-to-windows-last-buffer] #'+hel/last-buffer
      [remap evil-buffer-new]                    #'+hel/new-buffer
      [remap evil-write-all]                     #'+hel/save-all
      [remap evil-show-registers]                #'consult-register
      [remap evil-show-marks]                    #'consult-mark
      [remap evil-show-jumps]                    #'consult-global-mark
      [remap evil-quit-all-with-error-code]      #'kill-emacs
      [remap +eval:replace-region]               #'+eval/region-and-replace)


;;
;;; Editing

(after! hel
  (hel-keymap-global-set :state '(normal emacs)
    "SPC" 'doom/leader)

  (hel-keymap-global-set :state 'normal
    "K"   #'+lookup/documentation
    "g D" #'+lookup/references
    "g i" #'+lookup/implementations
    "g f" #'+lookup/file
    ;; spelling, as in vim
    "z =" #'ispell-word
    "z g" #'+spell/add-word
    "] s" #'+spell/next-error
    "[ s" #'+spell/previous-error
    ;; git hunks and TODOs
    "] g" #'+vc-gutter/next-hunk
    "[ g" #'+vc-gutter/previous-hunk
    "] t" #'hl-todo-next
    "[ t" #'hl-todo-previous
    ;; folds
    "z a" #'+fold/toggle
    "z c" #'+fold/close
    "z o" #'+fold/open
    "z M" #'+fold/close-all
    "z R" #'+fold/open-all)

  ;; Make window commands work from insert state too. This replaces C-w's
  ;; delete-word, which C-<backspace> still does.
  (hel-keymap-global-set :state 'insert
    "C-w"   'hel-window-map
    "C-SPC" #'completion-at-point)
  (dolist (map (list prog-mode-map text-mode-map))
    (hel-keymap-set map :state 'insert "C-w" nil))
  (after! conf-mode
    (hel-keymap-set conf-mode-map :state 'insert "C-w" nil))

  ;; when Esc has nothing left to clear, let it close popups, as Doom expects
  (defadvice! +hel-escape-a (fn &rest args)
    :around #'hel-normal-state-escape
    (if (or hel--extend-selection (region-active-p) hel-search--session
            hel-executing-command-for-fake-cursor)
        (apply fn args)
      (run-hook-with-args-until-success 'doom-escape-hook))))

;; one Esc closes the minibuffer, rather than entering normal state there
(after! hel
  (hel-keymap-set minibuffer-mode-map :state 'insert
    "<escape>" #'doom/escape))

(map! :after vertico
      :map vertico-map
      "C-j" #'vertico-next
      "C-k" #'vertico-previous)


;; Show the state in the modeline, because doom-modeline doesn't support hel.
(defadvice! +hel-modeline-state-a (fn &rest args)
  :around #'doom-modeline-segment--modals
  (if-let* ((icon (and (bound-and-true-p hel-local-mode)
                       (pcase hel-state
                         ('normal '("N" doom-modeline-evil-normal-state "nf-md-alpha_n_circle"))
                         ('insert '("I" doom-modeline-evil-insert-state "nf-md-alpha_i_circle"))
                         ('emacs  '("E" doom-modeline-evil-emacs-state "nf-md-alpha_e_circle"))))))
      (concat (doom-modeline-spc)
              (doom-modeline--modal-icon (nth 0 icon) (nth 1 icon)
                                         (format "Hel %s state" hel-state)
                                         (nth 2 icon)))
    (apply fn args)))


;;
;;; Special buffers

;; These buffers have their own single-key commands. Add the motions, and move
;; the commands they replace to the keys evil-collection used.
(after! (hel magit)
  (hel-keymap-set magit-mode-map :state 'emacs
    "j"   #'next-line
    "k"   #'previous-line
    "g g" #'beginning-of-buffer
    "g j" #'magit-section-forward-sibling
    "g k" #'magit-section-backward-sibling
    "g r" #'magit-refresh
    "G"   #'end-of-buffer
    "x"   #'magit-delete-thing       ; `k' in Magit's own menus
    "o"   #'magit-reset-quickly))    ; `x' in Magit's own menus

(after! (hel dired)
  (hel-keymap-set dired-mode-map :state 'emacs
    "h"   #'dired-up-directory
    "j"   #'dired-next-line
    "k"   #'dired-previous-line
    "l"   #'dired-find-file
    "g g" #'beginning-of-buffer
    "g r" #'revert-buffer
    "G"   #'end-of-buffer))

(after! (hel pdf-view)
  (hel-keymap-set pdf-view-mode-map :state 'emacs
    "h"   #'image-backward-hscroll
    "j"   #'pdf-view-next-line-or-next-page
    "k"   #'pdf-view-previous-line-or-previous-page
    "l"   #'image-forward-hscroll
    "J"   #'pdf-view-next-page-command
    "K"   #'pdf-view-previous-page-command
    "g g" #'pdf-view-first-page
    "G"   #'pdf-view-last-page
    "C-d" #'pdf-view-scroll-up-or-next-page
    "C-u" #'pdf-view-scroll-down-or-previous-page
    "C-f" #'pdf-view-next-page-command
    "C-b" #'pdf-view-previous-page-command
    "o"   #'pdf-outline
    "z m" #'pdf-view-midnight-minor-mode))

;; agent-shell's diff review: y accepts, n / p move between hunks, q asks
(after! (hel agent-shell-diff)
  (hel-set-initial-state 'agent-shell-diff-mode 'emacs))

(after! hel
  (hel-keymap-set +dashboard-mode-map :state 'emacs
    "j" #'forward-button
    "k" #'backward-button))


;;
;;; Terminals

;; Insert state types into the terminal, and Esc goes to whatever is running there
;; (fish's vi mode, Claude Code, yazi, less, nvim, ...), as in ghostty. `C-g'
;; enters normal state, which moves around the output using ghostel's own
;; read-only mode. `i' or `a' goes back to insert state. `C-w' runs window
;; commands here too; `C-q C-w' sends it to the terminal.
(after! ghostel
  (setq ghostel-readonly-default-mode 'emacs   ; keep showing new output
        ghostel-readonly-fast-exit nil))       ; letters are motions

(defun +hel/ghostel-escape ()
  "Send Esc to the terminal."
  (interactive)
  (ghostel-send-key "escape"))

(defun +hel/ghostel-paste ()
  "Go back to the terminal and paste."
  (interactive)
  (ghostel-readonly-exit)
  (ghostel-yank))

(after! (hel ghostel)
  (hel-set-initial-state 'ghostel-mode 'insert)

  (add-hook! 'ghostel-readonly-change-hook
    (defun +hel-ghostel-sync-state-h ()
      "Match the state to whether keys go to the terminal."
      (when hel-local-mode
        (if (memq ghostel--input-mode '(copy emacs))
            (hel-switch-state 'normal)
          (hel-disable-multiple-cursors-mode)   ; the terminal has only one
          (hel-switch-state 'insert)))))

  ;; Run terminal commands once, however many cursors there are, instead of
  ;; asking about each. Repeating them sends keys twice, or toggles normal state
  ;; straight back off. Load the saved answers first, so that these win.
  (hel-load-whitelists)
  (mapatoms
   (lambda (sym)
     (when (and (string-match-p "\\`\\(?:\\+hel/\\)?ghostel-" (symbol-name sym))
                (commandp sym))
       (hel-set-single-cursor-command sym))))

  ;; In insert state, show the cursor the program asks for (fish's vi mode uses a
  ;; block for normal and a bar for insert) instead of hel's.
  (defadvice! +hel-ghostel-cursor-a (&rest _)
    :after #'hel-update-cursor
    (when (and (derived-mode-p 'ghostel-mode)
               (eq hel-state 'insert))
      (ghostel--apply-cursor-style)))

  ;; Draw a program's block cursor hollow, so its normal mode (after Esc) looks
  ;; different from hel's (after `C-g').
  (defadvice! +hel-ghostel-hollow-block-a (fn)
    :around #'ghostel--apply-cursor-style
    (let ((ghostel--cursor-style          ; 1 is block, 3 is hollow
           (if (eq ghostel--cursor-style 1) 3 ghostel--cursor-style)))
      (funcall fn)))

  (hel-keymap-set ghostel-mode-map :state 'insert
    "<escape>" #'+hel/ghostel-escape
    "C-g"      #'ghostel-readonly-enter
    "C-SPC"    #'ghostel--send-event)

  ;; The buffer doesn't hold a fullscreen program's history (Claude Code, less,
  ;; ...), so C-u and C-d page the program instead. Ghostel would send C-g to the
  ;; program, so pressing it twice in insert state would leak the second one.
  (hel-keymap-set ghostel-mode-map :state 'normal
    "C-g" #'hel-normal-state-escape
    "i"   #'ghostel-readonly-exit
    "a"   #'ghostel-readonly-exit
    "p"   #'+hel/ghostel-paste
    "[ p" #'ghostel-previous-prompt
    "] p" #'ghostel-next-prompt
    "C-u" (cmds! (ghostel-alt-screen-p) (cmd! (ghostel-send-key "prior")) #'hel-scroll-up)
    "C-d" (cmds! (ghostel-alt-screen-p) (cmd! (ghostel-send-key "next")) #'hel-scroll-down)))
