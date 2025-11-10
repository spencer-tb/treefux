function wt-purge
    set worktrees_base "$HOME/worktrees"
    
    if not test -d $worktrees_base
        echo "No worktrees directory found at $worktrees_base"
        return 0
    end
    
    echo "⚠️  WARNING: This will DELETE ALL repo directories in $worktrees_base"
    echo "   This will remove EVERYTHING and cannot be undone!"
    echo ""
    
    # List all repo directories
    set repo_dirs
    for dir in $worktrees_base/*
        if test -d $dir
            set repo_dirs $repo_dirs $dir
        end
    end
    
    if test (count $repo_dirs) -eq 0
        echo "No repo directories found in $worktrees_base"
        return 0
    end
    
    echo "Found "(count $repo_dirs)" repo directories:"
    for dir in $repo_dirs
        if test -d $dir
            set branch_count (ls -1 $dir 2>/dev/null | wc -l | string trim)
            echo "  - "(basename $dir)" ($branch_count items)"
        end
    end
    echo ""
    
    read -P "⚠️  DELETE ALL of $worktrees_base? Type 'yes' to confirm: " confirm
    echo
    
    if test "$confirm" = "yes"
        # First, try to prune git worktree registrations
        echo "Step 1: Pruning git worktree registrations..."
        set possible_repo_locations ~/Ethereum/clients ~/Projects ~
        
        for dir in $repo_dirs
            set repo_name (basename $dir)
            
            # Try to find and prune the main repo
            for location in $possible_repo_locations
                if test -d $location/$repo_name/.git
                    echo "  Pruning $repo_name at $location/$repo_name..."
                    git -C $location/$repo_name worktree prune -v
                    break
                end
            end
        end
        
        echo ""
        echo "Step 2: Deleting worktree directories..."
        for dir in $repo_dirs
            if test -d $dir
                echo "Removing $dir..."
                rm -rf "$dir"
                if test $status -eq 0
                    echo "  ✓ Deleted"
                else
                    echo "  ✗ Failed to delete"
                end
            end
        end
        echo ""
        echo "Done!"
    else
        echo "Cancelled. (You must type 'yes' exactly)"
    end
end