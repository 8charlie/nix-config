if test (uname) = Darwin
    abbr -a drs 'sudo darwin-rebuild switch --flake ~/.dotfiles'
    # nixpkgs's _7zz names its binary 7zz; on Linux, p7zip provides 7z
    alias 7z 7zz
else
    abbr -a nrs 'sudo nixos-rebuild switch --flake ~/.dotfiles'
end

abbr -a ec emacsclient

fish_vi_key_bindings
# Emacs takes C-w for window commands, and fish leaves these unbound
bind -M insert ctrl-backspace backward-kill-path-component
bind -M insert alt-backspace backward-kill-path-component

set -U fish_greeting ""
set fish_cursor_default block
set fish_cursor_insert line
# the shape programs start with; Claude Code, for one, never sets its own
set fish_cursor_external line
# fish_add_path skips dirs already on PATH, so nested shells don't add it again
fish_add_path -g ~/.local/bin
#export LD_LIBRARY_PATH="$NIX_LD_LIBRARY_PATH"

# Doom's ghostel loads its own fish integration (cd tracking, prompts and
# `ghostel_cmd`).
if test "$INSIDE_EMACS" = ghostel
    # open git commits, Alt+E command edits, etc. in this Emacs, not a nested helix
    set -gx EDITOR emacsclient
    set -gx VISUAL emacsclient

    # `e file` opens files in this Emacs, not a nested helix
    function e
        for f in $argv
            ghostel_cmd find-file (realpath $f)
        end
    end
end
