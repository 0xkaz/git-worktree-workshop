#!/bin/bash
# Print a readable list of Git worktrees.

set -e

echo "🌳 Git Worktree List"
echo "===================="
echo ""

# Resolve the repository root so paths can be shown relative to it.
REPO_ROOT=$(git rev-parse --show-toplevel)

# Collect worktree information and format it.
git worktree list --porcelain | awk -v root="$REPO_ROOT" '
BEGIN {
    count = 0
}
/^worktree/ {
    if (count > 0) {
        print_worktree()
    }
    path = $2
    count++
}
/^HEAD/ {
    commit = substr($2, 1, 7)
}
/^branch/ {
    branch = $2
    gsub(/^refs\/heads\//, "", branch)
}
/^detached/ {
    branch = "(detached HEAD)"
}
END {
    if (count > 0) {
        print_worktree()
    }
    print "\nTotal: " count " worktree(s)"
}

function print_worktree() {
    # Show the path relative to the repository root.
    rel = path
    if (index(rel, root) == 1) {
        rel = "." substr(rel, length(root) + 1)
    }

    # Pick an emoji based on the branch type.
    if (branch ~ /^feature\//) {
        emoji = "🚀"
        type = "Feature"
    } else if (branch ~ /^bugfix\//) {
        emoji = "🐛"
        type = "Bugfix"
    } else if (branch ~ /^hotfix\//) {
        emoji = "🔥"
        type = "Hotfix"
    } else if (branch == "main" || branch == "master") {
        emoji = "🏠"
        type = "Main"
    } else {
        emoji = "📁"
        type = "Other"
    }

    printf "%s %-10s %s\n", emoji, type, branch
    printf "   📍 Path:   %s\n", rel
    printf "   🔖 Commit: %s\n", commit
    print ""
}
'

# Show disk usage.
echo ""
echo "💾 Disk Usage"
echo "=================="
if command -v du &> /dev/null; then
    du -sh worktrees/* 2>/dev/null | awk '{printf "   %s\t%s\n", $1, $2}' || echo "   The worktrees directory was not found"
fi

# Suggested actions.
echo ""
echo "💡 Suggested Actions"
echo "=================="
echo "   • Create a new worktree: ./scripts/create-worktree.sh <branch-name> [type]"
echo "   • Remove a worktree:     git worktree remove <path>"
echo "   • Clean up stale refs:   git worktree prune"
