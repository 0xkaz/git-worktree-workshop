#!/bin/bash
# Smoke test for the worktree helper scripts.
#
# Runs create-worktree.sh and list-worktrees.sh inside a throwaway git
# repository and asserts that the expected files are produced. A stub
# "cursor" command is placed on PATH so the test never launches a real editor.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Create an isolated temporary workspace and clean it up on exit.
TMP_DIR="$(mktemp -d)"
cleanup() { rm -rf "$TMP_DIR"; }
trap cleanup EXIT

# Stub the "cursor" command so create-worktree.sh does not open an editor.
mkdir -p "$TMP_DIR/bin"
cat > "$TMP_DIR/bin/cursor" << 'EOF'
#!/bin/bash
echo "[stub cursor] $*"
EOF
chmod +x "$TMP_DIR/bin/cursor"
export PATH="$TMP_DIR/bin:$PATH"

# Set up a throwaway git repository.
REPO="$TMP_DIR/repo"
mkdir -p "$REPO"
cd "$REPO"
git init -q
git config user.email "test@example.com"
git config user.name "smoke test"
echo "# smoke" > README.md
git add README.md
git commit -q -m "init"

fail() { echo "❌ FAIL: $1"; exit 1; }

echo "▶ create-worktree.sh"
bash "$SCRIPT_DIR/create-worktree.sh" demo feature

# Assert the expected artifacts exist.
[ -d "worktrees/demo" ]                       || fail "worktree directory not created"
[ -f "worktrees/demo/.vscode/settings.json" ] || fail ".vscode/settings.json missing"
[ -f "worktrees/demo/.cursorrules" ]          || fail ".cursorrules missing"
[ -f "worktrees/demo/.gitmessage" ]           || fail ".gitmessage missing"
git show-ref --verify --quiet refs/heads/feature/demo || fail "branch feature/demo not created"

echo "▶ list-worktrees.sh"
output="$(bash "$SCRIPT_DIR/list-worktrees.sh")"
echo "$output" | grep -q "feature/demo" || fail "list-worktrees.sh did not list feature/demo"

echo "✅ All smoke tests passed"
