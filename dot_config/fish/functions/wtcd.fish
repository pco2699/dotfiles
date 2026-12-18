function wtcd --description 'cd to a worktree by branch name'
    if test (count $argv) -lt 1
        echo "usage: wtcd <branch>" >&2
        return 2
    end
    set -l branch $argv[1]
    set -l main_worktree (git worktree list --porcelain 2>/dev/null | string match -rg '^worktree (.+)' | head -1)
    if test -z "$main_worktree"
        echo "wtcd: not in a git repo" >&2
        return 1
    end
    set -l repo (basename $main_worktree)
    set -l safe_branch (string replace -a '/' '-' -- $branch)
    set -l wt_path "$HOME/.worktrees/$repo/$safe_branch"
    if not test -d $wt_path
        echo "wtcd: $wt_path does not exist" >&2
        return 1
    end
    cd $wt_path
end
