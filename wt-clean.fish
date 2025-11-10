function wt-clean
    if test (count $argv) -eq 0
        echo "Usage: wt-clean <repo-name>"
        echo "Example: wt-clean go-ethereum"
        return 1
    end
    
    set repo_name $argv[1]
    set worktrees_dir "$HOME/worktrees/$repo_name"
    
    # Check if worktrees directory exists
    if not test -d $worktrees_dir
        echo "No worktrees directory found at $worktrees_dir"
        return 1
    end
    
    # Find the main repo to run git commands
    # Look in common locations or search
    set possible_repos ~/Ethereum/clients/$repo_name ~/Projects/$repo_name ~/$repo_name
    set repo_root ""
    
    for repo in $possible_repos
        if test -d $repo/.git
            set repo_root $repo
            break
        end
    end
    
    if test -z "$repo_root"
        echo "Could not find main repo for $repo_name"
        echo "Manually specify path or just delete $worktrees_dir if you're sure"
        return 1
    end
    
    echo "Found main repo at: $repo_root"
    echo "Cleaning up stale worktree registrations..."
    git -C $repo_root worktree prune -v
    
    # Get list of valid worktrees from git
    set valid_worktrees (git -C $repo_root worktree list | awk '{print $1}')
    
    # Find orphaned directories
    set orphaned_dirs
    for dir in $worktrees_dir/*
        if test -d $dir
            if not contains $dir $valid_worktrees
                set orphaned_dirs $orphaned_dirs $dir
            end
        end
    end
    
    if test (count $orphaned_dirs) -eq 0
        echo "No orphaned worktree directories found!"
        return 0
    end
    
    echo ""
    echo "Found orphaned directories:"
    for dir in $orphaned_dirs
        echo "  - "(basename $dir)
    end
    
    read -P "Delete these orphaned directories? [y/N] " -n 1 confirm
    echo
    
    if test "$confirm" = "y" -o "$confirm" = "Y"
        for dir in $orphaned_dirs
            echo "Removing $dir..."
            rm -rf $dir
        end
        echo "Done!"
    else
        echo "Cancelled."
    end
end
