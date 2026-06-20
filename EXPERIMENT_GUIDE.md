English | [日本語](./EXPERIMENT_GUIDE.ja.md)

# Claude Code Parallel Operation Experiment Guide

This guide walks through experiments for running Claude Code in parallel using git worktrees.

## Experiment 1: Basic Parallel Operation

### Steps

1. **Open two terminal windows**

2. **Develop feature-a in Terminal 1**
   ```bash
   cd worktrees/feature-a
   claude
   ```
   Instruct Claude Code to:
   - Create a new feature file `feature_a.py`
   - Implement a simple function

3. **Fix bugfix-123 in Terminal 2**
   ```bash
   cd worktrees/bugfix-123
   claude
   ```
   Instruct Claude Code to:
   - Create a bug fix file `bugfix.py`
   - Implement error handling

### Expected Results

- Both Claude instances run independently
- You can edit different files in each worktree
- The instances do not interfere with each other's work

## Experiment 2: Different Versions of the Same File

### Steps

1. **Create a shared file on the main branch**
   ```bash
   # In the root directory
   echo "# Common Module\nversion = '1.0.0'" > common.py
   git add common.py
   git commit -m "Add common module"
   ```

2. **Make different changes in each worktree**
   - feature-a: Update the version to 2.0.0
   - bugfix-123: Update the version to 1.0.1

### Things to Verify

- Whether independent changes are possible in each worktree
- How conflicts occur and how to resolve them

## Experiment 3: Parallel Development Workflow

### Scenario

When you need to handle an urgent bug fix while adding a new feature to the project.

### Steps

1. **Start developing the new feature in feature-a**
   - Create a data processing module
   - Add test code

2. **An urgent bug is reported**
   - Switch to the bugfix-123 worktree
   - Fix the bug and test it

3. **Merge the bug fix into the main branch**
   ```bash
   cd worktrees/bugfix-123
   git add .
   git commit -m "Fix critical bug"
   git push origin bugfix-123
   # Create a PR and merge it
   ```

4. **Continue developing feature-a**
   - Pull in the changes from the main branch
   - Complete the development

## Experiment 4: Performance and Resource Usage

### Metrics to Measure

- Memory usage of each Claude instance
- File system performance
- Speed of Git operations

### Steps

1. **Launch a system monitor**
   ```bash
   # macOS
   open -a "Activity Monitor"
   
   # Linux
   htop
   ```

2. **Start multiple Claude instances**

3. **Edit large files simultaneously**

## Troubleshooting

### Common Issues

1. **Cannot create a worktree**
   - If the branch already exists, omit the `-b` option
   - If the directory already exists, use a different name

2. **Claude Code won't start**
   - Move into each worktree directory before starting it
   - Check that the `claude` command is on your PATH

3. **Changes affect other worktrees**
   - Use `git status` to confirm the current worktree
   - Make sure you are working in the correct directory

## Best Practices

1. **Use descriptive directory names**
   - `worktrees/feature-<feature-name>`
   - `worktrees/bugfix-<ticket-number>`

2. **Clean up regularly**
   ```bash
   # Check which worktrees are in use
   git worktree list
   
   # Remove unneeded worktrees
   git worktree remove <path>
   ```

3. **Initialize the environment in each worktree**
   - Install the required dependencies
   - Verify configuration files

## Summary

Running Claude Code in parallel with Git worktrees enables efficient development. Use these experiments to understand the benefits and caveats of this feature, and apply it to your real-world development.
