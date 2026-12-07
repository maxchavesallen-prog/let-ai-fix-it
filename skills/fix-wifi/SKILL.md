---
name: fix-wifi
description: "Use when Wi-Fi or internet on a Windows PC is slow, laggy or dropping. Tests the router and the internet separately to find which one is the problem, then suggests the smallest fix."
---

# Fix Wi-Fi

1. Run the test. It only reads and takes about 10 seconds:
   `powershell -NoProfile -ExecutionPolicy Bypass -File "${CLAUDE_PLUGIN_ROOT}/scripts/scan-wifi.ps1"`
2. Work out where the problem is:
   - **Router slow or missing answers:** the Wi-Fi link is weak. Move closer, use the 5 GHz band when near the router, or use a cable.
   - **Router fine, internet slow or missing answers:** the router or the provider. Restart the router, then contact the provider if it stays.
   - **Both fine, DNS slow or failed:** offer to clear the DNS cache with `ipconfig /flushdns`.
   - **Everything fine:** say so. Ask when it happens, and run the test again while it is bad.
3. Suggest one fix at a time, smallest first. Ask before each, then run the test again and compare.

## Rules

- Ask before anything that cuts the connection, such as restarting the adapter. Warn that Claude may lose its connection too.
- Do not run a network reset unless everything else failed and the user agrees. It removes saved Wi-Fi networks and VPN settings.
- Never show or ask for the Wi-Fi password.
- Get drivers only from Windows Update or the PC maker's site.
