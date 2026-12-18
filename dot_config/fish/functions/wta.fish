function wta --description 'Add a git worktree under ~/.worktrees/<repo>/<branch>'
    if test (count $argv) -lt 1
        echo "usage: wta <branch> [base-ref]" >&2
        return 2
    end
    set -l branch $argv[1]
    set -l base_ref $argv[2]

    set -l main_worktree (git worktree list --porcelain 2>/dev/null | string match -rg '^worktree (.+)' | head -1)
    if test -z "$main_worktree"
        echo "wta: not in a git repo" >&2
        return 1
    end
    set -l repo (basename $main_worktree)
    set -l safe_branch (string replace -a '/' '-' -- $branch)
    set -l wt_path "$HOME/.worktrees/$repo/$safe_branch"

    if test -d $wt_path
        echo "wta: $wt_path already exists — cd-ing in" >&2
        cd $wt_path
        return 0
    end

    mkdir -p (dirname $wt_path); or return 1

    if git -C $main_worktree show-ref --verify --quiet "refs/heads/$branch"
        git -C $main_worktree worktree add $wt_path $branch; or return 1
    else if git -C $main_worktree show-ref --verify --quiet "refs/remotes/origin/$branch"
        git -C $main_worktree worktree add --track -b $branch $wt_path "origin/$branch"; or return 1
    else if test -n "$base_ref"
        git -C $main_worktree worktree add -b $branch $wt_path $base_ref; or return 1
    else
        git -C $main_worktree worktree add -b $branch $wt_path; or return 1
    end

    cd $wt_path
end
