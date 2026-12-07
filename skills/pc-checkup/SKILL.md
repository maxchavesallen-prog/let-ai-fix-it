---
name: pc-checkup
description: "Use when the user wants a general check of a Windows PC, says it is slow without saying why, or does not know where to start. Runs the read-only space, startup and network scans and points to the one fix that matters most."
---

# PC checkup

1. Run the three scans. They only read:
   - `powershell -NoProfile -ExecutionPolicy Bypass -File "${CLAUDE_PLUGIN_ROOT}/scripts/scan-space.ps1"`
   - `powershell -NoProfile -ExecutionPolicy Bypass -File "${CLAUDE_PLUGIN_ROOT}/scripts/scan-startup.ps1"`
   - `powershell -NoProfile -ExecutionPolicy Bypass -File "${CLAUDE_PLUGIN_ROOT}/scripts/scan-wifi.ps1"`
2. Give one line for each: space, startup, internet. Mark it **fine** or **worth fixing**, with the measured number.
3. Recommend the single most useful fix and ask if they want it. Then follow `free-up-space`, `speed-up-startup` or `fix-wifi`.

If everything is fine, say so. Do not invent problems.
