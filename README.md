# treefux

## git worktrees + fish + tmux

Fish shell functions for seamlessly managing git worktrees with tmux integration, designed for use with CLI coding LLMs.

## Why?

This tool is built for developers using AI coding assistants like **Claude Code**, **Cursor CLI**, or similar tools. Work on multiple branches simultaneously with separate AI instances in dedicated tmux windows - no conflicts, no context switching pain.

**The Problem:** Running multiple AI coding sessions on different branches in the same repo causes conflicts and requires constant stashing/checkout cycles.

**The Solution:** Each branch gets its own isolated workspace (worktree) in its own tmux window. Run Claude Code on a feature branch in window 1 while another AI assistant works on a bugfix in window 2 - all on the same repository, completely isolated.

### Key Benefits

- 🚀 Create worktrees with a single command
- 🪟 Automatic tmux session/window management
- 🧹 Clean up orphaned worktrees easily
- 📁 Organized directory structure (`~/worktrees/repo-name/branch-name`)
- ⚡ Fast branch switching without checkout conflicts
- 🔄 Each worktree is fully isolated - separate dependencies, builds, AI sessions

## Requirements

- [Fish Shell](https://fishshell.com/)
- [tmux](https://github.com/tmux/tmux)
- Git 2.5+ (for worktree support)

## Quick Start

Note you must be inside a git repo (can be a worktree repo).

```fish
# Create a worktree for a new feature
wt feat/add-auth

# Start your AI coding assistant
claude-code
# or: aider, cursor, copilot, etc.

# In another tmux window (Ctrl+b c), work on something else
wt bugfix/fix-login

# Switch between windows: Ctrl+b n (next) or Ctrl+b p (previous)
# Each AI runs independently in its own workspace

# Done? Clean up
wt-exit
```

## Installation

1. Clone this repo and/or copy the fish functions to `~/.config/fish/functions/`

```fish
# Copy each function to your fish functions directory
cp wt.fish ~/.config/fish/functions/
cp wt-exit.fish ~/.config/fish/functions/
cp wt-clean.fish ~/.config/fish/functions/
cp wt-purge.fish ~/.config/fish/functions/
```

2. Reload your fish config or restart your shell

```fish
source ~/.config/fish/config.fish
```

## Usage

### `wt <branch-name>`

Create a new worktree (or open existing worktree). Both will automatically open them with the `wts` (worktrees) tmux session.

```fish
# Create new branch + worktree
wt feat/new-feature

# Checkout existing branch as worktree
wt bugfix/issue-123

# If worktree already exists, opens it in tmux
wt feat/new-feature
```

**Behavior:**

- Creates worktree at `~/worktrees/<repo-name>/<branch-name>`
- If in tmux: opens new window
- If not in tmux: creates/attaches to session named `wts`
- All windows show `repo-name/branch-name` format
- If branch is checked out in main repo, automatically switches main to master/main

### `wt-exit`

Delete current worktree and close tmux window.

```fish
# From inside a worktree
wt-exit
```

**Behavior:**

- Removes worktree from git
- Deletes worktree directory
- Closes tmux window (if in tmux)
- No confirmation prompt (use with care!)

### `wt-clean <repo-name>`

Clean up orphaned worktrees for a specific repository.

```fish
wt-clean go-ethereum
```

**Behavior:**

- Prunes stale git worktree registrations
- Finds directories in `~/worktrees/<repo-name>/` not registered with git
- Shows what will be deleted
- Asks for confirmation before deleting

### `wt-purge`

Nuclear option - DELETE ALL repo directories in `~/worktrees/`.

```fish
wt-purge
```

**Behavior:**

- Shows all repo directories in `~/worktrees/` (e.g., `go-ethereum/`, `my-project/`)
- Displays how many worktrees are in each repo directory
- **DELETES entire repo folders** from `~/worktrees/`
- Warns with multiple confirmations
- Requires explicit confirmation before deletion
- Reminder to run `git worktree prune` in main repos afterward

⚠️ **WARNING:** This deletes `~/worktrees/go-ethereum/`, `~/worktrees/my-project/`, etc. - everything!

## Directory Structure

```
~/worktrees/
├── go-ethereum/
│   ├── feat-login/
│   ├── bugfix-123/
│   └── eip-7904/
├── my-project/
│   ├── feature-x/
│   └── refactor/
└── another-repo/
    └── experiment/
```

## Tmux Integration

- **Session name:** `wts` (worktrees session)
- **Window names:** `repo-name/branch-name`
- All worktrees live in the same tmux session for easy navigation

Example tmux status line:

```
[wts]0:go-ethereum/feat-login  1:go-ethereum/bugfix-123*  2:my-project/feature-x
```

### Code Review & Debugging

- Review PR in one window while working in another
- Debug production while developing new features
- Compare branches without checkout churn

## Tips

### General

- Your branches are always safe - `wt-exit` only removes the workspace, not the branch
- Use `git worktree list` to see all active worktrees
- Main repo stays clean - work happens in `~/worktrees/`
- Each worktree is independent - different dependencies, builds, etc.

## Troubleshooting

**"fatal: 'branch' is already checked out"**

- The branch is checked out in your main repo or another worktree
- The tool will try to automatically switch main repo to master/main
- If it persists, manually checkout a different branch in main repo

**"Worktree already exists" but won't open in tmux**

- You're already in tmux - it won't open another window for existing worktrees
- Exit the worktree and run `wt branch-name` again from outside

**Orphaned worktrees after crashes**

- Run `wt-clean <repo-name>` to clean up
- Or use `wt-purge` to clean everything

## Contributing

Feel free to open issues or submit PRs!

## License

MIT
