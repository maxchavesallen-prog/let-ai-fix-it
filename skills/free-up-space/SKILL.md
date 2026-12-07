---
name: free-up-space
description: "Use when a Windows PC's C: drive (or another drive) is full or low on space, or the user asks what is using disk space or wants a game moved to another drive. Scans first, shows a list, and changes only what the user approves."
---

# Free up space

1. Run the scan. It only reads, and can take a few minutes:
   `powershell -NoProfile -ExecutionPolicy Bypass -File "${CLAUDE_PLUGIN_ROOT}/scripts/scan-space.ps1"`
   Add `-Drive D:` for another drive. Note the free space at the start.
2. Show a short numbered list, biggest first: what it is, its size, and one of **safe to clear**, **your call**, or **leave alone**. Say what each thing is in plain words.
3. Ask which numbers to do. Do nothing until the user answers, and do only those.
4. Make the approved changes, then read the free space again and report before and after. Use the measured numbers, never estimates.

## Rules

- Never delete inside `C:\Windows` by hand. For the Windows Update cache and system files, open Settings > System > Storage > Temporary files and let the user choose there.
- Never delete from Documents, Desktop, Pictures, Videos, Downloads or a cloud-synced folder unless the user names the exact files.
- Never delete an app's folder. Uninstall it through Settings > Apps or its own uninstaller, after a yes for that app.
- In temp folders, skip files that are in use. Ask the user to close a browser before clearing its cache. Clear only its cache, never its profile, passwords or history.
- Pass exact full paths to delete commands. Check each resolved path is inside the approved folder, and do not follow links.

## Moving a game to another drive

1. If the launcher has its own move option (Steam, Epic, Xbox), use that.
2. Otherwise check that the other drive is an internal NTFS drive with enough room, and that the game and launcher are closed.
3. Copy with `robocopy "<old>" "<new>" /E /COPY:DAT /DCOPY:DAT /XJ /R:1 /W:1`. Exit codes 0 to 7 are fine; 8 or more means it failed, so stop.
4. Compare file count and total size of both folders. If they differ, stop.
5. Rename the old folder to `<old>.backup`, then link it: `New-Item -ItemType Junction -Path "<old>" -Target "<new>"`.
6. Ask the user to open the game and check their saves. Delete the backup only after they say it works.
