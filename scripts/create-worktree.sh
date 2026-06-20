#!/bin/bash
# Create a Git worktree and open it in Cursor.

set -e

# Print usage and exit.
usage() {
    echo "Usage: $0 <branch-name> [branch-type]"
    echo "  branch-name: name of the branch to create"
    echo "  branch-type: one of feature, bugfix, hotfix (default: feature)"
    echo ""
    echo "Examples:"
    echo "  $0 user-authentication feature"
    echo "  $0 fix-login-error bugfix"
    exit 1
}

# Validate arguments.
if [ $# -lt 1 ]; then
    usage
fi

BRANCH_NAME=$1
BRANCH_TYPE=${2:-feature}

# Configure settings based on the branch type.
case $BRANCH_TYPE in
    feature)
        BRANCH_PREFIX="feature/"
        COLOR_THEME="GitHub Dark Default"
        ACTIVITY_BAR_COLOR="#2a4e2a"
        WINDOW_TITLE="🚀 Feature"
        ;;
    bugfix)
        BRANCH_PREFIX="bugfix/"
        COLOR_THEME="GitHub Light Default"
        ACTIVITY_BAR_COLOR="#4e2a2a"
        WINDOW_TITLE="🐛 Bugfix"
        ;;
    hotfix)
        BRANCH_PREFIX="hotfix/"
        COLOR_THEME="One Dark Pro"
        ACTIVITY_BAR_COLOR="#4e4e2a"
        WINDOW_TITLE="🔥 Hotfix"
        ;;
    *)
        echo "Error: unknown branch type '$BRANCH_TYPE'"
        usage
        ;;
esac

FULL_BRANCH_NAME="${BRANCH_PREFIX}${BRANCH_NAME}"
WORKTREE_PATH="worktrees/$BRANCH_NAME"

echo "🌳 Creating worktree..."
echo "  Branch: $FULL_BRANCH_NAME"
echo "  Path:   $WORKTREE_PATH"

# Create the worktree.
if git worktree add "$WORKTREE_PATH" -b "$FULL_BRANCH_NAME" 2>/dev/null; then
    echo "✅ Worktree created"
else
    # The branch already exists; reuse it.
    echo "⚠️  Branch already exists. Reusing the existing branch..."
    git worktree add "$WORKTREE_PATH" "$FULL_BRANCH_NAME"
fi

# Create the .vscode directory.
mkdir -p "$WORKTREE_PATH/.vscode"

# Write VSCode/Cursor settings.
cat > "$WORKTREE_PATH/.vscode/settings.json" << EOF
{
  "window.title": "$WINDOW_TITLE $BRANCH_NAME - \${activeEditorShort}",
  "workbench.colorTheme": "$COLOR_THEME",
  "workbench.colorCustomizations": {
    "activityBar.background": "$ACTIVITY_BAR_COLOR",
    "statusBar.background": "$ACTIVITY_BAR_COLOR"
  }
}
EOF

# Write the .cursorrules file.
case $BRANCH_TYPE in
    feature)
        cat > "$WORKTREE_PATH/.cursorrules" << EOF
This project is the development branch for the new feature "$BRANCH_NAME".

Key guidelines:
- Focus on implementing the new feature
- Maintain compatibility with existing functionality
- Prioritize readability and maintainability
- Add appropriate tests
- Consider the impact on performance
EOF
        ;;
    bugfix)
        cat > "$WORKTREE_PATH/.cursorrules" << EOF
This project is the bugfix branch "$BRANCH_NAME".

Key guidelines:
- Identify and fix the root cause of the problem
- Solve the problem with minimal changes
- Always add regression tests
- Do not change existing behavior
- Clarify the scope of impact of the fix
EOF
        ;;
    hotfix)
        cat > "$WORKTREE_PATH/.cursorrules" << EOF
This project is the emergency hotfix branch "$BRANCH_NAME".

Key guidelines:
- Make a fix that can be deployed immediately
- Keep risk to a minimum
- Test thoroughly
- Prepare a rollback plan
- Document the fix in detail
EOF
        ;;
esac

# Write a Git commit message template.
case $BRANCH_TYPE in
    feature)
        cat > "$WORKTREE_PATH/.gitmessage" << EOF
feat:

# Describe the new feature here
# - What was added
# - Why it is needed
# - How it works
EOF
        ;;
    bugfix)
        cat > "$WORKTREE_PATH/.gitmessage" << EOF
fix:

# Describe the fix here
# - What was wrong
# - How it was fixed
# - Scope of impact

Fixes #
EOF
        ;;
    hotfix)
        cat > "$WORKTREE_PATH/.gitmessage" << EOF
hotfix:

# Describe the emergency fix here
# - Severity of the problem
# - What was fixed
# - Test results

Critical: Yes/No
EOF
        ;;
esac

# Configure the commit message template for this worktree.
cd "$WORKTREE_PATH"
git config commit.template .gitmessage

echo "📁 Created the following files:"
echo "  - .vscode/settings.json"
echo "  - .cursorrules"
echo "  - .gitmessage"

# Open in Cursor.
if command -v cursor &> /dev/null; then
    echo "🚀 Opening the project in Cursor..."
    cursor .
else
    echo "⚠️  The 'cursor' command was not found"
    echo "Open the following directory manually:"
    echo "  $(pwd)"
fi

echo ""
echo "✨ Setup complete!"
echo "Next steps:"
echo "  1. cd $WORKTREE_PATH"
echo "  2. Install dependencies (e.g. npm install)"
echo "  3. Start developing"
