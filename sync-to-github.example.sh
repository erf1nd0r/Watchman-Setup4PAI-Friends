#!/bin/bash
# Auto-sync to GitHub triggered by Watchman
#
# SETUP:
# 1. Copy this file to .watchman/sync-to-github.sh
# 2. Update REPO_PATH below to your local path
# 3. Make executable: chmod +x .watchman/sync-to-github.sh

REPO_PATH="/path/to/PAI-Friends"  # <-- UPDATE THIS

cd "$REPO_PATH"

# Debounce: exit if another sync is running
LOCKFILE="/tmp/pai-friends-sync.lock"
if [ -f "$LOCKFILE" ]; then
    exit 0
fi
touch "$LOCKFILE"
trap "rm -f $LOCKFILE" EXIT

# Wait a moment for writes to complete
sleep 2

# Pull remote changes first (rebase to keep history clean)
git pull --rebase origin main 2>/dev/null || true

# Check for changes
if git status --porcelain | grep -q .; then
    git add -A
    git commit -m "Auto-sync: $(date '+%Y-%m-%d %H:%M:%S')"
    git push origin main
fi
