function wt-purge
    set worktrees_base "$HOME/worktrees"
    
    if not test -d $worktrees_base
        echo "No worktrees directory found at $worktrees_base"
        return 0
    end
    
    echo "⚠️  WARNING: This will scan ALL repos in $worktrees_base"
    echo "   prune git worktree registrations, and delete orphaned directories."
    echo ""
    
    # First, try to prune all repos
    echo "Step 1: Pruning git worktree registrations..."
    set possible_repo_locations ~/Ethereum/clients ~/Projects ~
    
    for repo_dir in $worktrees_base/*
        if not test -d $repo_dir
            continue
        end
        
        set repo_name (basename $repo_dir)
        
        # Try to find the main repo
        for location in $possible_repo_locations
            if test -d $location/$repo_name/.git
                echo "  Pruning $repo_name..."
                git -C $location/$repo_name worktree prune -v
                break
            end
        end
    end
    
    echo ""
    echo "Step 2: Finding orphaned directories..."
    
    set all_orphaned
    set repo_count 0
    
    # Scan each repo directory for orphaned dirs
    for repo_dir in $worktrees_base/*
        if not test -d $repo_dir
            continue
        end
        
        set repo_name (basename $repo_dir)
        set repo_count (math $repo_count + 1)
        
        # Find the main repo to check valid worktrees
        set valid_worktrees
        for location in $possible_repo_locations
            if test -d $location/$repo_name/.git
                set valid_worktrees (git -C $location/$repo_name worktree list | awk '{print $1}')
                break
            end
        end
        
        # Find orphaned dirs
        for dir in $repo_dir/*
            if test -d $dir
                if test (count $valid_worktrees) -eq 0
                    # Couldn't find main repo, consider all orphaned
                    set all_orphaned $all_orphaned $dir
                else if not contains $dir $valid_worktrees
                    set all_orphaned $all_orphaned $dir
                end
            end
        end
    end
    
    if test (count $all_orphaned) -eq 0
        echo "No orphaned directories found!"
        return 0
    end
    
    echo ""
    echo "Found "(count $all_orphaned)" orphaned directories across $repo_count repos:"
    for dir in $all_orphaned
        echo "  - $dir"
    end
    echo ""
    
    read -P "⚠️  Delete ALL these directories? This cannot be undone! [y/N] " -n 1 confirm
    echo
    
    if test "$confirm" = "y" -o "$confirm" = "Y"
        for dir in $all_orphaned
            echo "Removing $dir..."
            rm -rf $dir
        end
        echo "Done! Deleted "(count $all_orphaned)" directories."
    else
        echo "Cancelled."
    end
end