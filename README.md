# Watchman Auto-Sync Setup

This repository uses Watchman to automatically sync changes to GitHub whenever files are modified.

## How It Works

1. **Watchman** monitors the folder for file changes
2. When changes are detected, it triggers a sync script
3. The script pulls remote changes first (rebase), then commits and pushes local changes
4. A startup task ensures the watch persists across reboots

This provides **two-way sync**: changes from other machines are pulled whenever a local change triggers the script.

### Ignored Paths

The following directories are excluded from triggering syncs:
- `.git/`
- `.watchman/`
- `.obsidian/`

## Files in This Folder

| File | Platform | Description |
|------|----------|-------------|
| `sync-to-github.example.sh` | macOS/Linux | Bash sync script |
| `trigger.example.json` | macOS/Linux | Watchman trigger config |
| `sync-to-github.example.ps1` | Windows | PowerShell sync script |
| `trigger.example.windows.json` | Windows | Watchman trigger config (Windows paths) |
| `watchman-task.example.xml` | Windows | Task Scheduler config |

---

## macOS Setup

### 1. Install Watchman

```bash
brew install watchman
```

### 2. Clone the Repository

```bash
git clone git@github.com:USERNAME/PAI-Friends.git
cd PAI-Friends
```

### 3. Create Config Directory and Copy Examples

```bash
mkdir -p .watchman
cp WATCHMAN-SETUP/sync-to-github.example.sh .watchman/sync-to-github.sh
cp WATCHMAN-SETUP/trigger.example.json .watchman/trigger.json
chmod +x .watchman/sync-to-github.sh
```

### 4. Update Paths

Edit both files in `.watchman/` and replace `/path/to/PAI-Friends` with your actual path.

### 5. Start the Watchman Watch

```bash
watchman watch /path/to/PAI-Friends
```

### 6. Register the Trigger

```bash
watchman -j < /path/to/PAI-Friends/.watchman/trigger.json
```

### 7. (Optional) Set Up LaunchAgent for Persistence

Create `~/Library/LaunchAgents/com.pai-friends.watchman-sync.plist`:

```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>Label</key>
    <string>com.pai-friends.watchman-sync</string>
    <key>ProgramArguments</key>
    <array>
        <string>/bin/bash</string>
        <string>-c</string>
        <string>/opt/homebrew/bin/watchman watch /path/to/PAI-Friends &amp;&amp; /opt/homebrew/bin/watchman -j &lt; /path/to/PAI-Friends/.watchman/trigger.json</string>
    </array>
    <key>RunAtLoad</key>
    <true/>
    <key>StandardOutPath</key>
    <string>/tmp/pai-friends-watchman.log</string>
    <key>StandardErrorPath</key>
    <string>/tmp/pai-friends-watchman.err</string>
</dict>
</plist>
```

Then load it:

```bash
launchctl load ~/Library/LaunchAgents/com.pai-friends.watchman-sync.plist
```

### 8. Configure SSH for Automatic Authentication

Add these lines to your GitHub host in `~/.ssh/config`:

```
Host github.com
  AddKeysToAgent yes
  UseKeychain yes
```

Then add your SSH key to the agent (one-time):

```bash
ssh-add --apple-use-keychain ~/.ssh/your-github-key
```

---

## Windows Setup

### 1. Install Watchman

**Option A: Chocolatey**
```powershell
choco install watchman
```

**Option B: Manual**
Download from [Watchman releases](https://github.com/facebook/watchman/releases) and add to PATH.

### 2. Clone the Repository

```powershell
git clone git@github.com:USERNAME/PAI-Friends.git
cd PAI-Friends
```

### 3. Create Config Directory and Copy Examples

```powershell
mkdir .watchman
copy WATCHMAN-SETUP\sync-to-github.example.ps1 .watchman\sync-to-github.ps1
copy WATCHMAN-SETUP\trigger.example.windows.json .watchman\trigger.json
```

### 4. Update Paths

Edit both files in `.watchman\` and replace `C:\path\to\PAI-Friends` with your actual path.

### 5. Allow PowerShell Scripts

```powershell
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
```

### 6. Start the Watchman Watch

```powershell
watchman watch "C:\path\to\PAI-Friends"
```

### 7. Register the Trigger

```powershell
Get-Content .watchman\trigger.json | watchman -j
```

### 8. (Optional) Set Up Task Scheduler for Persistence

**Option A: Command line**
```powershell
# Edit watchman-task.example.xml first to update paths and username
schtasks /create /xml "WATCHMAN-SETUP\watchman-task.example.xml" /tn "PAI-Friends-Watchman-Sync"
```

**Option B: GUI**
1. Open Task Scheduler
2. Action > Import Task
3. Select `WATCHMAN-SETUP\watchman-task.example.xml`
4. Update paths and username in the task settings

### 9. Configure SSH for Automatic Authentication

Ensure your SSH key is added to the ssh-agent:

```powershell
# Start ssh-agent if not running
Start-Service ssh-agent

# Add your key
ssh-add $env:USERPROFILE\.ssh\your-github-key
```

To auto-start ssh-agent, set the service to automatic:
```powershell
Set-Service ssh-agent -StartupType Automatic
```

---

## Management Commands

### macOS

```bash
# Check status
watchman watch-list
watchman trigger-list /path/to/PAI-Friends
launchctl list | grep pai-friends

# View logs
cat /tmp/pai-friends-watchman.log
cat /tmp/pai-friends-watchman.err

# Stop/start sync
watchman watch-del /path/to/PAI-Friends
watchman watch /path/to/PAI-Friends && watchman -j < .watchman/trigger.json

# LaunchAgent control
launchctl unload ~/Library/LaunchAgents/com.pai-friends.watchman-sync.plist
launchctl load ~/Library/LaunchAgents/com.pai-friends.watchman-sync.plist

# Complete removal
watchman watch-del /path/to/PAI-Friends
launchctl unload ~/Library/LaunchAgents/com.pai-friends.watchman-sync.plist
rm ~/Library/LaunchAgents/com.pai-friends.watchman-sync.plist
brew uninstall watchman
```

### Windows

```powershell
# Check status
watchman watch-list
watchman trigger-list "C:\path\to\PAI-Friends"
schtasks /query /tn "PAI-Friends-Watchman-Sync"

# View logs (check %TEMP% for any output)
watchman log-level debug

# Stop/start sync
watchman watch-del "C:\path\to\PAI-Friends"
watchman watch "C:\path\to\PAI-Friends"
Get-Content .watchman\trigger.json | watchman -j

# Task Scheduler control
schtasks /end /tn "PAI-Friends-Watchman-Sync"
schtasks /run /tn "PAI-Friends-Watchman-Sync"

# Complete removal
watchman watch-del "C:\path\to\PAI-Friends"
schtasks /delete /tn "PAI-Friends-Watchman-Sync" /f
choco uninstall watchman  # or remove manually
```

---

## Troubleshooting

### Sync Not Triggering

1. Check if watchman is running: `watchman watch-list`
2. Verify trigger exists: `watchman trigger-list /path/to/PAI-Friends`
3. Enable debug logging: `watchman log-level debug`

### Permission Denied (macOS/Linux)

Ensure the sync script is executable:
```bash
chmod +x .watchman/sync-to-github.sh
```

### Script Blocked (Windows)

Ensure PowerShell execution policy allows scripts:
```powershell
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
```

### Git Push Fails

Ensure SSH keys are configured for the GitHub remote:
```bash
ssh -T git@github.com
```

On Windows, ensure ssh-agent is running and has your key:
```powershell
ssh-add -l
```
