status is-interactive; or exit

# vi key bindings. Binds below go into both normal (default) and insert mode;
# fish_vi_key_bindings only resets its own preset binds, so these survive.
set -g fish_key_bindings fish_vi_key_bindings

# Ctrl+R history search is provided by PatrickF1/fzf.fish
for mode in default insert
    bind -M $mode ctrl-f fzf_select_ghq # fzf ghq repository jump on Ctrl+F
    bind -M $mode 'ctrl-]' fzf_select_cd # fzf change directory on Ctrl+]
end

# Ctrl+E accepts the autosuggestion one character at a time, as in emacs mode
bind -M insert ctrl-e forward-char
