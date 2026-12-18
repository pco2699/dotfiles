function wtl --description 'List worktrees plus local branches without a worktree'
    if not git rev-parse --git-dir >/dev/null 2>&1
        echo "wtl: not in a git repo" >&2
        return 1
    end

    echo "worktrees:"
    git worktree list | sed 's/^/  /'

    set -l in_worktree (git worktree list --porcelain | string match -rg '^branch refs/heads/(.+)')
    set -l all_branches (git for-each-ref --format='%(refname:short)' refs/heads/)
    set -l orphans
    for b in $all_branches
        if not contains -- $b $in_worktree
            set -a orphans $b
        end
    end

    if test (count $orphans) -gt 0
        echo
        echo "branches without worktree:"
        for b in $orphans
            echo "  $b"
        end
    end
end
