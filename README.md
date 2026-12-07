# Let AI Fix It

A free Claude Code plugin that helps fix everyday Windows problems. It scans first, shows you a list, and is told to ask before changing anything.

| Ask for | What it does |
|---|---|
| `/let-ai-fix-it:free-up-space` | Finds what is filling your C: drive and clears only what you approve |
| `/let-ai-fix-it:speed-up-startup` | Shows what opens with Windows and helps you turn off what you don't need |
| `/let-ai-fix-it:fix-wifi` | Works out if the problem is your Wi-Fi or your internet provider |
| `/let-ai-fix-it:check-accounts` | Lists the user accounts on your PC and explains each one |
| `/let-ai-fix-it:pc-checkup` | Checks space, startup and Wi-Fi, and tells you what to fix first |

## Install

You need Windows 10 or 11 and [Claude Code](https://claude.com/claude-code), which may need a paid Claude plan. In Claude Code, type these one at a time:

```
/plugin marketplace add maxchavesallen-prog/let-ai-fix-it
```

```
/plugin install let-ai-fix-it@let-ai-fix-it
```

Restart Claude Code, then type `/let-ai-fix-it:pc-checkup`, or just say "my C: drive is full".

## No Claude Code?

You can still do a lot of this for free:

1. Open Settings > System > Storage on your PC.
2. Take a screenshot and send it to Claude at [claude.ai](https://claude.ai). Ask "what's safe to remove here?"
3. Open Temporary files in the same menu and clear what you don't need. Untick Downloads if you want to keep those.

## Is it safe?

- The scripts in [`scripts`](scripts) only read. They don't delete, move, install or upload anything. The Wi-Fi test pings your router and 1.1.1.1, and looks up example.com.
- What the scans print, such as folder, app and account names, goes to Claude as part of your chat.
- Changes are made by Claude, not the scripts. Read each request before you approve it, and back up anything important first. AI can make mistakes.

Not made by or affiliated with Anthropic or Microsoft. [MIT license](LICENSE).
