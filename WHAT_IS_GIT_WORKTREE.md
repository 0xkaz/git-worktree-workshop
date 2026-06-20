English | [日本語](./WHAT_IS_GIT_WORKTREE.ja.md)

# What Is Git Worktree?

## Overview

Git worktree is a feature that lets you create multiple working directories (working trees) from a single Git repository. With it, you can check out several branches at once in different directories and work on them in parallel.

## Why Do You Need Git Worktree?

### The Traditional Problem

With ordinary Git, you can only check out one branch at a time. This becomes inconvenient in situations like the following:

1. **When an urgent bug fix is needed**
   - A critical bug surfaces while you are developing a new feature
   - You have to stash or commit your in-progress changes
   - You then switch branches, fix the bug, and have to switch back to your original work

2. **When you want to develop multiple features in parallel**
   - You need to check branch B while working on branch A
   - Frequent branch switching wastes time

3. **When you want to inspect different versions simultaneously**
   - Comparing production and development code
   - Running tests against multiple versions

### How Git Worktree Solves It

With Git worktree, you can:
- **Open multiple branches at once**: each branch lives in its own independent directory
- **Avoid context switching**: switch between tasks simply by changing directories
- **Work without interruption**: no need to stash or make temporary commits

## How It Works

```
repository/
├── .git/                    # Main Git directory (shared)
├── main-branch-files/       # Main working tree
└── worktrees/
    ├── feature-a/          # Working tree for the feature-a branch
    └── bugfix-123/         # Working tree for the bugfix-123 branch
```

### Key Points

1. **Git history is shared**: every worktree references the same `.git` directory
2. **Files are independent**: each worktree has its own file system
3. **Branches are exclusive**: you cannot check out the same branch in multiple worktrees

## Basic Commands

### Creating a Worktree

```bash
# Create a worktree along with a new branch
git worktree add <path> -b <new-branch>

# Create a worktree from an existing branch
git worktree add <path> <existing-branch>

# Examples
git worktree add ../project-feature feature-branch
git worktree add ./worktrees/bugfix bugfix-123
```

### Managing Worktrees

```bash
# List all worktrees
git worktree list

# Example output:
# /Users/name/project              abc1234 [main]
# /Users/name/project-feature      def5678 [feature-branch]
# /Users/name/project/worktrees/bugfix  ghi9012 [bugfix-123]
```

### Removing a Worktree

```bash
# Remove a worktree
git worktree remove <path>

# Clean up references to worktrees that are no longer in use
git worktree prune
```

## Practical Examples

### Example 1: Urgent Bug Fix

```bash
# In the middle of feature development...
$ pwd
/Users/name/my-project  # Working on the feature-xyz branch

# An urgent bug is reported
$ git worktree add ../my-project-hotfix -b hotfix-001

# Move to the bug-fix directory
$ cd ../my-project-hotfix

# Fix the bug and commit
$ vim src/critical-file.js
$ git add .
$ git commit -m "Fix critical bug"
$ git push origin hotfix-001

# Return to your original work (its state is preserved as-is)
$ cd ../my-project
```

### Example 2: Testing Multiple Versions Simultaneously

```bash
# Test v1.0 and v2.0 at the same time
$ git worktree add ./test-v1 v1.0
$ git worktree add ./test-v2 v2.0

# Run tests for each version
$ cd test-v1 && npm test
$ cd ../test-v2 && npm test
```

## Pros and Cons

### Pros
- ✅ Work on multiple branches at the same time
- ✅ Reduces context-switching overhead
- ✅ No need to stash or make temporary commits
- ✅ Easy to compare different versions
- ✅ Useful for parallel builds in CI/CD pipelines

### Cons
- ❌ Consumes additional disk space
- ❌ May require reinstalling dependencies in each worktree
- ❌ The same branch cannot be used in multiple worktrees
- ❌ Easy to clutter your setup if you forget to manage worktrees

## Best Practices

1. **Use a consistent naming convention**
   ```bash
   git worktree add ./wt-feature-<name> feature/<name>
   git worktree add ./wt-bugfix-<id> bugfix/<id>
   ```

2. **Clean up regularly**
   ```bash
   # Check for unneeded worktrees
   git worktree list
   
   # Remove them
   git worktree remove <path>
   ```

3. **Manage them in a dedicated directory**
   ```
   project/
   ├── main/           # Main working directory
   └── worktrees/      # Directory dedicated to worktrees
       ├── feature-a/
       └── bugfix-123/
   ```

4. **Document worktrees in your README**
   - So team members can grasp the current worktree layout
   - Clearly state the purpose of each worktree

## Summary

Git worktree is an extremely useful feature in modern development workflows. It really shines in situations such as:

- 🚀 Fast context switching in agile development
- 🐛 Immediate response to urgent bug fixes
- 🔄 Parallel processing in continuous integration
- 📊 Comparing and validating multiple versions

Used appropriately, it can dramatically improve your development efficiency.
