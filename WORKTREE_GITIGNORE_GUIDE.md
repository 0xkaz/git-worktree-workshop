English | [日本語](./WORKTREE_GITIGNORE_GUIDE.ja.md)

# Should You Gitignore the Worktree Directory?

## Conclusion: Yes, You Should

Git worktree directories **should always be added to `.gitignore`**.

## Why

### 1. They Depend on the Local Environment

Worktrees are created and managed individually by each developer:
- Different branch layouts for each developer
- Placement tailored to individual working styles
- Local, experimental changes

### 2. They Prevent Circular Git References

A worktree directory contains a `.git` file, and committing it would:
- Create a state where a Git repository exists inside a Git repository
- Cause unexpected behavior and errors
- Unnecessarily increase the repository's size

### 3. Security and Privacy

- Local configuration files
- Uncommitted, experimental code
- Personal notes and TODOs

## Recommended .gitignore Configuration

```gitignore
# Git Worktree directory
/worktrees/
```

### A More Comprehensive Configuration

Depending on the project, consider naming patterns such as the following:

```gitignore
# Common Git Worktree patterns
/worktrees/
/wt-*/
*-worktree/
*.worktree/
```

## Exceptional Cases

### When You Should Not Gitignore

In special cases such as the following, you may want to include worktree-related files in the repository:

1. **Worktree setup scripts**
   ```
   scripts/create-worktree.sh    # ✅ commit this
   worktrees/feature-a/          # ❌ do not commit
   ```

2. **Worktree templates**
   ```
   .worktree-template/           # ✅ commit this
   worktrees/                    # ❌ do not commit
   ```

3. **Documentation**
   ```
   docs/worktree-guide.md        # ✅ commit this
   WORKTREE_SETUP.md             # ✅ commit this
   ```

## Best Practices

### 1. Standardize Across the Team

By including the `.gitignore` file in the repository, you can:
- Apply the same rules across the entire team
- Ensure new members automatically pick up the correct configuration
- Prevent the risk of committing files by mistake

### 2. Document It in the README

```markdown
## Development Environment Setup

This project uses Git worktree.
The `worktrees/` directory is included in `.gitignore`,
so you are free to create worktrees.

Example:
\`\`\`bash
git worktree add worktrees/feature-x feature/x
\`\`\`
```

### 3. Make Use of a Global gitignore

Add personal settings to your global gitignore:

```bash
# Add to ~/.gitignore_global
my-worktrees/
personal-wt-*/

# Configure Git
git config --global core.excludesfile ~/.gitignore_global
```

## Summary

✅ **Always gitignore worktree directories**
- Because they are files that depend on the local environment
- To prevent circular Git references
- To avoid conflicts between team members

✅ **Clearly distinguish the exceptions**
- Scripts and templates can be committed
- Documentation should be actively shared

✅ **Share a common understanding across the team**
- Include `.gitignore` in the repository
- Explain usage in the README
- Standardize naming conventions
