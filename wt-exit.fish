function wt-exit
    set current_dir (pwd)
    
    # Check if we're in a worktree
    if not string match -q "*/worktrees/*" $current_dir
        echo "Not in a worktree directory!"
        return 1
    end
    
    # Get the main repo root
    set repo_root (git worktree list | grep -v "$HOME/worktrees/" | head -n 1 | awk '{print $1}')
    
    # If in tmux, kill the window and remove worktree in background
    if set -q TMUX
        set wt_path $current_dir
        tmux kill-window
        # Run removal in background since window is being killed
        fish -c "cd '$repo_root' && git worktree remove '$wt_path'" &
    else
        # Not in tmux, just cd out and remove
        cd $repo_root
        git worktree remove $current_dir
    end
end