English | [日本語](./CURSOR_WORKTREE_MANAGEMENT.ja.md)

# How to Manage Git Worktrees Efficiently in the Cursor Editor

## Overview

Cursor is a VSCode-based editor with built-in AI features. Combining it with Git worktrees lets you work on multiple branches in parallel far more efficiently.

## Worktree Management Basics in Cursor

### 1. Working with Multiple Windows

In Cursor, opening each worktree in its own window gives you a visually separated development environment.

```bash
# Open each worktree in Cursor
cursor worktrees/feature-a
cursor worktrees/bugfix-123
```

### 2. Workspace Settings

By placing a dedicated `.vscode/settings.json` in each worktree, you can apply different settings per branch.

```json
// worktrees/feature-a/.vscode/settings.json
{
  "window.title": "🚀 Feature A - ${activeEditorShort}",
  "workbench.colorTheme": "GitHub Dark Default",
  "workbench.colorCustomizations": {
    "activityBar.background": "#2a4e2a",
    "statusBar.background": "#2a4e2a"
  }
}
```

```json
// worktrees/bugfix-123/.vscode/settings.json
{
  "window.title": "🐛 Bugfix 123 - ${activeEditorShort}",
  "workbench.colorTheme": "GitHub Light Default",
  "workbench.colorCustomizations": {
    "activityBar.background": "#4e2a2a",
    "statusBar.background": "#4e2a2a"
  }
}
```

## Recommended Extensions

### 1. Git Graph
Lets you visually inspect the relationships between worktrees.

**Install:**
```bash
cursor --install-extension mhutchie.git-graph
```

**Usage:**
- Click the Git Graph icon in the sidebar
- The branch for each worktree is displayed visually

### 2. GitLens
Lets you track the change history of each worktree in detail.

**Install:**
```bash
cursor --install-extension eamodio.gitlens
```

**Settings for worktrees:**
```json
{
  "gitlens.views.repositories.showWorktrees": true,
  "gitlens.views.worktrees.showBranchComparison": true
}
```

### 3. Project Manager
Lets you switch between multiple worktrees with ease.

**Install:**
```bash
cursor --install-extension alefragnani.project-manager
```

**Project settings:**
```json
// ~/Library/Application Support/Code/User/projects.json
[
  {
    "name": "MyProject - Main",
    "rootPath": "/path/to/project",
    "tags": ["main"],
    "enabled": true
  },
  {
    "name": "MyProject - Feature A",
    "rootPath": "/path/to/project/worktrees/feature-a",
    "tags": ["feature"],
    "enabled": true
  },
  {
    "name": "MyProject - Bugfix 123",
    "rootPath": "/path/to/project/worktrees/bugfix-123",
    "tags": ["bugfix"],
    "enabled": true
  }
]
```

## Integration with Cursor AI Features

### 1. Isolating Context

Provide Cursor AI with a different context in each worktree:

```markdown
<!-- worktrees/feature-a/.cursorrules -->
This project is the development branch for new feature A.
Keep the following points in mind:
- Adding new API endpoints
- Maintaining compatibility with existing code
- Optimizing performance
```

```markdown
<!-- worktrees/bugfix-123/.cursorrules -->
This project is a bug-fix branch.
Keep the following points in mind:
- Solve the problem with minimal changes
- Add regression tests
- Do not change existing behavior
```

### 2. AI-Generated Commit Messages

Set up an appropriate commit message template in each worktree:

```bash
# worktrees/feature-a/.gitmessage
feat: 

# Describe the new feature here
```

```bash
# worktrees/bugfix-123/.gitmessage
fix: 

# Describe the fix and the impact of the bug here
Fixes #123
```

## An Efficient Workflow

### 1. Configuring a Task Runner

Place a `.vscode/tasks.json` in each worktree:

```json
{
  "version": "2.0.0",
  "tasks": [
    {
      "label": "Switch to Main",
      "type": "shell",
      "command": "cursor ${workspaceFolder}/../../",
      "problemMatcher": []
    },
    {
      "label": "Run Tests",
      "type": "shell",
      "command": "npm test",
      "group": "test"
    },
    {
      "label": "Create PR",
      "type": "shell",
      "command": "gh pr create --fill",
      "problemMatcher": []
    }
  ]
}
```

### 2. Keyboard Shortcuts

Streamline worktree operations with `.vscode/keybindings.json`:

```json
[
  {
    "key": "cmd+shift+w",
    "command": "workbench.action.tasks.runTask",
    "args": "Switch to Main"
  },
  {
    "key": "cmd+shift+t",
    "command": "workbench.action.tasks.runTask",
    "args": "Run Tests"
  }
]
```

### 3. Customizing the Status Bar

Configure it so you can always tell which worktree you are in:

```json
{
  "window.title": "${dirty}${activeEditorShort}${separator}${rootName}${separator}[${rootPath}]"
}
```

## Troubleshooting

### 1. Cursor Does Not Recognize the Worktree

```bash
# Check the .git file
cat worktrees/feature-a/.git

# Verify that the correct path is set
# gitdir: /path/to/main/.git/worktrees/feature-a
```

### 2. An Extension Is Not Working Correctly

```bash
# Reinstall the extension in each worktree
cd worktrees/feature-a
cursor --install-extension <extension-id>
```

### 3. An Error Occurs During a Git Operation

```bash
# Check the integrity of the worktree
git worktree repair
```

## Best Practices

### 1. Organizing Your Workspace

```
project/
├── .vscode/               # Shared settings
│   └── extensions.json    # List of recommended extensions
├── main/                  # Main branch
└── worktrees/
    ├── .cursor-workspace  # Cursor workspace settings
    ├── feature-a/
    │   └── .vscode/       # Settings specific to Feature A
    └── bugfix-123/
        └── .vscode/       # Settings specific to Bugfix 123
```

### 2. Automation Script

```bash
#!/bin/bash
# create-worktree.sh

BRANCH_NAME=$1
WORKTREE_PATH="worktrees/$BRANCH_NAME"

# Create the worktree
git worktree add $WORKTREE_PATH -b $BRANCH_NAME

# Copy the VSCode settings
cp -r .vscode $WORKTREE_PATH/

# Open in Cursor
cursor $WORKTREE_PATH
```

### 3. Regular Maintenance

```bash
# List worktrees that are not in use
for wt in $(git worktree list --porcelain | grep "worktree" | cut -d' ' -f2); do
  if [ ! -d "$wt/.vscode" ]; then
    echo "Unused worktree: $wt"
  fi
done
```

## Summary

By combining the Cursor editor with Git worktrees, you get:

- 🎯 **Visual separation**: Identify each branch by color
- 🚀 **Efficient switching**: Jump between them instantly with Project Manager
- 🤖 **AI leverage**: A context optimized for each branch
- 📊 **Unified management**: Grasp the big picture with Git Graph

By taking advantage of these features, you can develop efficiently even on complex projects.
