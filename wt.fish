function wt
    if test (count $argv) -eq 0
        echo "Usage: wt <branch-name>"
        return 1
    end
    
    set branch $argv[1]
    
    # Get the main repo (first worktree that's NOT in ~/worktrees/)
    set repo_root (git worktree list | grep -v "$HOME/worktrees/" | head -n 1 | awk '{print $1}')
    or return 1
    set repo_name (basename $repo_root)
    
    set worktrees_dir "$HOME/worktrees/$repo_name"
    set worktree "$worktrees_dir/$branch"
    
    # Check if worktree already exists
    if test -d $worktree
        echo "Worktree $worktree already exists!"
        
        # If not in tmux, open it in tmux
        if not set -q TMUX
            set window_name "$repo_name/$branch"
            set session_name "wts"
            
            if tmux has-session -t $session_name 2>/dev/null
                tmux attach-session -t $session_name
                tmux new-window -c $worktree -n "$window_name"
            else
                tmux new-session -s $session_name -c $worktree -n "$window_name"
            end
        end
        
        return 0
    end
    
    # Create worktrees directory if it doesn't exist
    if not test -d $worktrees_dir
        mkdir -p $worktrees_dir
        or return 1
    end
    
    # Check if branch is currently checked out in main repo
    set current_branch (git -C $repo_root branch --show-current)
    if test "$current_branch" = "$branch"
        echo "Branch $branch is checked out in main repo, switching main to master/main..."
        if git -C $repo_root show-ref --verify --quiet refs/heads/master
            git -C $repo_root checkout master
            or return 1
        else if git -C $repo_root show-ref --verify --quiet refs/heads/main
            git -C $repo_root checkout main
            or return 1
        else
            echo "Error: Can't find master or main branch to switch to"
            return 1
        end
    end
    
    if git show-ref --verify --quiet refs/heads/$branch
        git worktree add -f $worktree $branch
        or return 1
    else
        git worktree add -f -b $branch $worktree
        or return 1
    end
    
    # Full window name with repo/branch
    set window_name "$repo_name/$branch"
    
    # Session name is "wts"
    if set -q TMUX
        tmux new-window -c $worktree -n "$window_name"
    else
        if tmux has-session -t wts 2>/dev/null
            tmux attach-session -t wts
            tmux new-window -c $worktree -n "$window_name"
        else
            tmux new-session -s wts -c $worktree -n "$window_name"
        end
    end
end