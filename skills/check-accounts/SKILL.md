---
name: check-accounts
description: "Use when the user asks which user accounts are on their Windows PC, sees an account they don't recognise, or worries someone else has access. Lists the accounts and explains each one."
---

# Check user accounts

1. Run the scan. It only reads:
   `powershell -NoProfile -ExecutionPolicy Bypass -File "${CLAUDE_PLUGIN_ROOT}/scripts/scan-accounts.ps1"`
2. List each account in plain words: what it is, on or off, and whether it is an administrator. Say which ones come with Windows. Those are normal, and normally off.
3. For accounts that were added, ask the user if they know them. Family members, a work setup, and some apps and developer tools create accounts. Do not guess who made one.
4. If nobody knows an account, suggest these in order: ask anyone who shares the PC, run a full Windows Security scan, then turn the account off rather than deleting it. Walk the user through it, and wait for a clear yes before any change.

## Rules

- An unknown account is not proof of hacking. Do not scare the user, and do not promise the PC is clean.
- Never turn off or change the account the user is signed in with, or the last administrator account.
- Never delete an account. That can delete its files.
- Never turn on the built-in Administrator or Guest account. Never change or ask for a password.
- On a work or school PC, tell the user to ask their IT team.
