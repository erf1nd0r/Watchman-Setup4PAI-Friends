# Auto-sync to GitHub triggered by Watchman (Windows)
#
# SETUP:
# 1. Copy this file to .watchman\sync-to-github.ps1
# 2. Update $RepoPath below to your local path
# 3. Ensure PowerShell execution policy allows scripts:
#    Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser

$RepoPath = "C:\path\to\PAI-Friends"  # <-- UPDATE THIS

Set-Location $RepoPath

# Debounce: exit if another sync is running
$LockFile = "$env:TEMP\pai-friends-sync.lock"
if (Test-Path $LockFile) {
    exit 0
}
New-Item -Path $LockFile -ItemType File -Force | Out-Null

try {
    # Wait a moment for writes to complete
    Start-Sleep -Seconds 2

    # Pull remote changes first (rebase to keep history clean)
    git pull --rebase origin main 2>$null

    # Check for changes
    $status = git status --porcelain
    if ($status) {
        git add -A
        $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
        git commit -m "Auto-sync: $timestamp"
        git push origin main
    }
}
finally {
    # Always remove lock file
    Remove-Item -Path $LockFile -Force -ErrorAction SilentlyContinue
}
