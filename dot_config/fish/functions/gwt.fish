function gwt --description 'Pick a ghq repo via fzf, then pick a worktree/branch with wt'
    set -l repo (ghq list -p | fzf --height 40% --reverse --prompt='ghq> ')
    or return 130
    cd $repo
    or return 1
    wt
end
