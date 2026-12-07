---
name: speed-up-startup
description: "Use when a Windows PC is slow to start or slow after login, or the user asks which apps open with Windows or what is using memory. Lists startup apps and turns off only the ones the user picks."
---

# Speed up startup

1. Run the scan. It only reads:
   `powershell -NoProfile -ExecutionPolicy Bypass -File "${CLAUDE_PLUGIN_ROOT}/scripts/scan-startup.ps1"`
2. Show the apps that are ON as a numbered list. Say what each one is in plain words, and suggest **can turn off** (chat apps, game launchers, updaters, music apps) or **keep** (antivirus, audio, touchpad and graphics drivers, backup or sync the user relies on). If you do not know an app, say so and suggest keeping it.
3. Explain that turning one off does not uninstall it. It just will not open by itself.
4. Ask which numbers to turn off. The simplest safe way is Task Manager > Startup apps > right-click > Disable, so walk the user through it.
5. Ask them to restart, then run the scan again and compare the number of apps that are on.

## Rules

- Never turn off antivirus or other security software.
- Never disable Windows services, edit other registry keys, or install a "PC booster".
- Do not promise a number of seconds saved. Report only what was measured.
- If it has been many days since the last restart, suggest a restart first.
