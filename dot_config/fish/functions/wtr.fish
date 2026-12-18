function wtr --description 'Remove a worktree by branch name (-D also force-deletes the branch)'
    argparse 'D/delete-branch' 'f/force' -- $argv
    or return 2

    if test (count $argv) -lt 1
        echo "usage: wtr [-D] [-f] <branch>" >&2
        return 2
    end
    set -l branch $argv[1]
    set -l main_worktree (git worktree list --porcelain 2>/dev/null | string match -rg '^worktree (.+)' | head -1)
    if test -z "$main_worktree"
        echo "wtr: not in a git repo" >&2
        return 1
    end
    set -l repo (basename $main_worktree)
    set -l safe_branch (string replace -a '/' '-' -- $branch)
    set -l wt_path "$HOME/.worktrees/$repo/$safe_branch"

    set -l rm_args worktree remove
    set -q _flag_force; and set -a rm_args --force
    set -a rm_args $wt_path

    git -C $main_worktree $rm_args; or return 1

    if set -q _flag_delete_branch
        git -C $main_worktree branch -D $branch
    end
end
