<p align="center">
  <img src="docs/images/banner.svg" alt="Claude Code: two accounts, one memory" width="100%">
</p>

<p align="center">
  <img alt="Windows 10/11" src="https://img.shields.io/badge/Windows-10%20%7C%2011-0078D4?logo=windows&logoColor=white">
  <img alt="VS Code" src="https://img.shields.io/badge/VS%20Code-Claude%20Code%20extension-007ACC?logo=visualstudiocode&logoColor=white">
  <img alt="PowerShell 5.1+" src="https://img.shields.io/badge/PowerShell-5.1%2B-5391FE?logo=powershell&logoColor=white">
  <img alt="No admin needed" src="https://img.shields.io/badge/admin-not%20required-2EA44F">
</p>

<p align="center">
  <b>English</b> · <a href="README.ar.md">العربية</a>
</p>

# Claude Code: Two Accounts, One Memory

Run a **personal** and a **work** Claude account at the same time in VS Code, each in its own window, while both share the **same project memory, chat history, skills and plugins**. When one account hits its usage limit, open the same project in the other window and keep going.

<table>
<tr>
<td width="50%" valign="top">
<picture><source media="(prefers-color-scheme: dark)" srcset="docs/visuals/icons/n1-dark.svg"><img src="docs/visuals/icons/n1-light.svg" width="24" height="24" alt=""></picture><br>
<b>Two accounts side by side</b><br>
normal VS Code for one account, a red-titled `VS Code - Work` for the other.
</td>
<td width="50%" valign="top">
<picture><source media="(prefers-color-scheme: dark)" srcset="docs/visuals/icons/n2-dark.svg"><img src="docs/visuals/icons/n2-light.svg" width="24" height="24" alt=""></picture><br>
<b>One memory</b><br>
memory files, past conversations, checkpoints, plans, skills and plugins are shared.
</td>
</tr>
<tr>
<td width="50%" valign="top">
<picture><source media="(prefers-color-scheme: dark)" srcset="docs/visuals/icons/n3-dark.svg"><img src="docs/visuals/icons/n3-light.svg" width="24" height="24" alt=""></picture><br>
<b>Continue across accounts</b><br>
resume the same conversation from History with the other account.
</td>
<td width="50%" valign="top">
<picture><source media="(prefers-color-scheme: dark)" srcset="docs/visuals/icons/n4-dark.svg"><img src="docs/visuals/icons/n4-light.svg" width="24" height="24" alt=""></picture><br>
<b>Right-click to open</b><br>
adds `Open with Code - Work` to the folder context menu.
</td>
</tr>
<tr>
<td width="50%" valign="top">
<picture><source media="(prefers-color-scheme: dark)" srcset="docs/visuals/icons/n5-dark.svg"><img src="docs/visuals/icons/n5-light.svg" width="24" height="24" alt=""></picture><br>
<b>Non-destructive</b><br>
your existing `~/.claude` and VS Code setup are never modified. One script undoes everything.
</td>
</tr>
</table>

---

## <picture><source media="(prefers-color-scheme: dark)" srcset="docs/visuals/icons/dot-dark.svg"><img src="docs/visuals/icons/dot-light.svg" width="22" height="22" alt=""></picture> Contents

- [The problem](#-the-problem)
- [How it works](#-how-it-works)
- [Requirements](#-requirements)
- [Quick start](#-quick-start)
- [Daily use](#-daily-use)
- [Options](#-options)
- [Uninstall](#-uninstall)
- [What is and isn't possible](#-what-is-and-isnt-possible)
- [Troubleshooting](#-troubleshooting)
- [Good practice](#-good-practice)
- [Project structure](#-project-structure)
- [License](#-license)

---

## <picture><source media="(prefers-color-scheme: dark)" srcset="docs/visuals/icons/dot-dark.svg"><img src="docs/visuals/icons/dot-light.svg" width="22" height="22" alt=""></picture> The problem

The Claude Code extension for VS Code stores its login in one place per Windows user: `~/.claude`. Signing in with your work email in one window switches **every** VS Code window to that account. The extension setting that could change this (`claudeCode.environmentVariables`) is machine-scoped, so it can't be set per project or per workspace.

Separating the accounts the obvious way, with two config folders, gives you two separate memories, which is exactly what you don't want.

## <picture><source media="(prefers-color-scheme: dark)" srcset="docs/visuals/icons/flow-dark.svg"><img src="docs/visuals/icons/flow-light.svg" width="22" height="22" alt=""></picture> How it works

<p align="center">
  <img src="docs/images/architecture.svg" alt="Architecture: two VS Code instances, two config folders, shared folders through junctions" width="100%">
</p>

1. **A second VS Code instance.** VS Code launched with `--user-data-dir` is a fully separate instance with its own settings. It still uses the same extensions folder, so your extensions are already there.
2. **A second Claude config folder.** That instance sets `CLAUDE_CONFIG_DIR=~/.claude-work` for the Claude extension, so it keeps its own login.
3. **Shared folders through junctions.** Inside `~/.claude-work`, the data folders are NTFS *junctions* that point back to `~/.claude`. Both accounts read and write the same files. Junctions need no admin rights.

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/visuals/shared-en-dark.svg">
    <img src="docs/visuals/shared-en-light.svg" alt="Shared and separate" width="100%">
  </picture>
</p>

| | Shared | Separate per account |
|---|:---:|:---:|
| Project memory and chat history (`projects/`) | ✅ | |
| Checkpoints / rewind (`file-history/`) | ✅ | |
| Plans and tasks (`plans/`, `tasks/`) | ✅ | |
| Skills, plugins, agents, commands | ✅ | |
| Global `CLAUDE.md` | ✅ imported with `@~/.claude/CLAUDE.md` | |
| `CLAUDE.md` inside each project | ✅ lives in the repo | |
| Login / usage limits | | ✅ |
| `settings.json` (permissions, model) | | ✅ copied once |
| MCP servers | | ✅ copied once |

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="https://skillicons.dev/icons?i=powershell,vscode,windows&theme=dark">
    <img src="https://skillicons.dev/icons?i=powershell,vscode,windows&theme=light" alt="powershell, vscode, windows" height="48">
  </picture>
</p>

## <picture><source media="(prefers-color-scheme: dark)" srcset="docs/visuals/icons/dot-dark.svg"><img src="docs/visuals/icons/dot-light.svg" width="22" height="22" alt=""></picture> Requirements

- Windows 10 or 11
- [VS Code](https://code.visualstudio.com/) (per-user install in `%LOCALAPPDATA%\Programs\Microsoft VS Code`, or pass `-CodeExe`)
- The [Claude Code extension](https://marketplace.visualstudio.com/items?itemName=anthropic.claude-code), already signed in once with your main account
- Two Claude accounts
- Windows PowerShell 5.1 (built in) or PowerShell 7

## <picture><source media="(prefers-color-scheme: dark)" srcset="docs/visuals/icons/dot-dark.svg"><img src="docs/visuals/icons/dot-light.svg" width="22" height="22" alt=""></picture> Quick start

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/visuals/steps-en-dark.svg">
    <img src="docs/visuals/steps-en-light.svg" alt="Quick start in three steps" width="100%">
  </picture>
</p>


**1. Get the scripts**

```powershell
git clone https://github.com/HishamSheta/claude-code-dual-accounts.git
```
```powershell
cd claude-code-dual-accounts
```

**2. Run the setup**

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\setup.ps1
```

<details>
<summary>Example output</summary>

```text
==> Claude config for the 'Work' account: C:\Users\you\.claude-work
    [ok]   created folder
    [ok]   projects -> shared with ~/.claude
    [ok]   file-history -> shared with ~/.claude
    [ok]   plans -> shared with ~/.claude
    [ok]   tasks -> shared with ~/.claude
    [ok]   skills -> shared with ~/.claude
    [ok]   plugins -> shared with ~/.claude
    [ok]   agents -> shared with ~/.claude
    [ok]   commands -> shared with ~/.claude
    [ok]   settings.json copied (permissions, plugins, model)
    [ok]   CLAUDE.md imports your main ~/.claude/CLAUDE.md (always in sync)
    [ok]   MCP servers copied

==> VS Code instance for 'Work': C:\Users\you\AppData\Roaming\Code-Work
    [ok]   keybindings.json copied from your main VS Code
    [ok]   settings.json written (your settings + Claude account + colors)

==> Desktop shortcut
    [ok]   C:\Users\you\Desktop\VS Code - Work.lnk

==> Folder right-click menu (current user only)
    [ok]   'Open with Code - Work' added
```
</details>

The script is safe to run again. Anything that already exists is reported as `[skip]`.

**3. Sign in once**

Open **VS Code - Work** from the desktop, open the Claude panel and sign in with your work account. Your normal VS Code keeps your current account.

## <picture><source media="(prefers-color-scheme: dark)" srcset="docs/visuals/icons/dot-dark.svg"><img src="docs/visuals/icons/dot-light.svg" width="22" height="22" alt=""></picture> Daily use

<p align="center">
  <img src="docs/images/side-by-side.svg" alt="Normal VS Code with the personal account next to the red VS Code - Work window" width="100%">
</p>

| You want to… | Do this |
|---|---|
| Work on a personal project | Open it in normal VS Code (or right-click → **Open with Code**) |
| Work on a work project | Open it in **VS Code - Work** (or right-click → **Open with Code - Work**) |
| Use both accounts at once | One project in each window |
| Continue when an account hits its limit | Follow the flow below |

<p align="center">
  <img src="docs/images/context-menu.svg" alt="Folder right-click menu with Open with Code - Work" width="620">
</p>

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/visuals/memory-en-dark.svg">
    <img src="docs/visuals/memory-en-light.svg" alt="One memory, two sign-ins" width="100%">
  </picture>
</p>

### Switching accounts when you hit the limit

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/visuals/limit-en-dark.svg">
    <img src="docs/visuals/limit-en-light.svg" alt="Switching accounts at the limit" width="100%">
  </picture>
</p>

The conversation, memory and checkpoints are already there because both windows use the same `projects/` folder.

## <picture><source media="(prefers-color-scheme: dark)" srcset="docs/visuals/icons/dot-dark.svg"><img src="docs/visuals/icons/dot-light.svg" width="22" height="22" alt=""></picture> Options

```powershell
.\scripts\setup.ps1 -Name Client -Color '#1E5A8B'
```

| Parameter | Default | Description |
|---|---|---|
| `-Name` | `Work` | Label for the second account. Letters and digits only. Creates `~/.claude-<name>`, `Code-<Name>`, `VS Code - <Name>`. |
| `-Color` | `#8B1E1E` | Title bar and status bar color of the second instance. |
| `-CodeExe` | per-user VS Code path | Path to `Code.exe`, for system-wide installs. |
| `-NoShortcut` | off | Skip the desktop shortcut. |
| `-NoContextMenu` | off | Skip the right-click menu entry. |

Run it again with a different `-Name` to add a third account.

## <picture><source media="(prefers-color-scheme: dark)" srcset="docs/visuals/icons/dot-dark.svg"><img src="docs/visuals/icons/dot-light.svg" width="22" height="22" alt=""></picture> Uninstall

Close the `VS Code - Work` window, then:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\uninstall.ps1
```

This removes the second login, the `Code-Work` instance data, the shortcut and the menu entry. **Your memory and chat history in `~/.claude` stay untouched**: the script unlinks the junctions before deleting anything.

The script asks for confirmation before it deletes anything. If you set it up with another name, pass the same name:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\uninstall.ps1 -Name Client
```

> [!WARNING]
> Don't delete `~/.claude-work` with `Remove-Item -Recurse` in Windows PowerShell 5.1. It follows junctions and can delete the real shared data in `~/.claude`. Use `uninstall.ps1`.

## <picture><source media="(prefers-color-scheme: dark)" srcset="docs/visuals/icons/dot-dark.svg"><img src="docs/visuals/icons/dot-light.svg" width="22" height="22" alt=""></picture> What is and isn't possible

| Scenario | Possible? | Notes |
|---|:---:|---|
| Two accounts at the same time, shared memory | **Yes** | This project |
| One VS Code, switch with **Claude Code: Logout** → sign in | **Yes** | No setup at all, but one account at a time |
| VS Code + another VS Code-based editor (e.g. Antigravity, Cursor) | **Yes** | Same idea; set the same setting in the other editor |
| A different account per window **inside one VS Code instance** | **No** | The login and the env-var setting are per instance |
| Automatic switch to the other account when the limit is hit | **No** | Switch by opening the project in the other window |
| Sharing **claude.ai chat** memory between accounts | **No** | That memory is stored server-side per account |
| Both accounts editing the **same project at the same moment** | **Partly** | Works, but they can overwrite each other's edits |

## <picture><source media="(prefers-color-scheme: dark)" srcset="docs/visuals/icons/dot-dark.svg"><img src="docs/visuals/icons/dot-light.svg" width="22" height="22" alt=""></picture> Troubleshooting

<details>
<summary><b>VS Code - Work still shows my personal account</b></summary>

Check that `%APPDATA%\Code-Work\User\settings.json` contains `claudeCode.environmentVariables` with `CLAUDE_CONFIG_DIR`, then close **all** `VS Code - Work` windows and open it again.
</details>

<details>
<summary><b>"Open with Code - Work" doesn't appear in the right-click menu</b></summary>

On Windows 11, click **Show more options** first. If it's still missing, close and reopen File Explorer.
</details>

<details>
<summary><b>"running scripts is disabled on this system"</b></summary>

Run the script with `powershell -ExecutionPolicy Bypass -File .\scripts\setup.ps1`. That bypasses the policy for that one run only.
</details>

<details>
<summary><b>VS Code is installed for all users</b></summary>

Pass the path: `.\scripts\setup.ps1 -CodeExe "C:\Program Files\Microsoft VS Code\Code.exe"`
</details>

<details>
<summary><b>The Work instance warns about a duplicate key in settings.json</b></summary>

Your main settings already had `workbench.colorCustomizations`. The setup puts its own block last so it wins. You can merge the two blocks by hand to remove the warning.
</details>

<details>
<summary><b>The Work account asks to trust a folder again</b></summary>

Expected. Folder trust is saved in each account's own config (`.claude.json`), not in the shared folders. Accept it once per project.
</details>

## <picture><source media="(prefers-color-scheme: dark)" srcset="docs/visuals/icons/dot-dark.svg"><img src="docs/visuals/icons/dot-light.svg" width="22" height="22" alt=""></picture> Good practice

- **Keep a `CLAUDE.md` in every project** (`/init` creates one). It travels with the repo and gives any account instant context.
- **Ask Claude to keep a short "Status / Next step" section** in that `CLAUDE.md`, so switching accounts mid-task is painless.
- **Commit before switching accounts.**
- **Don't run Claude on the same project in both windows at once.**
- **Check your employer's policy** before using a work account on personal projects, or the other way round.

## <picture><source media="(prefers-color-scheme: dark)" srcset="docs/visuals/icons/dot-dark.svg"><img src="docs/visuals/icons/dot-light.svg" width="22" height="22" alt=""></picture> Project structure

```text
claude-code-dual-accounts/
├── README.md              English documentation
├── README.ar.md           Arabic documentation
├── LICENSE                MIT license
├── scripts/
│   ├── setup.ps1          Creates the second account setup
│   └── uninstall.ps1      Removes it, keeping shared data
└── docs/
    ├── images/            Diagrams and mockups (SVG)
    └── visuals/           README visuals (SVG)
```

## <picture><source media="(prefers-color-scheme: dark)" srcset="docs/visuals/icons/dot-dark.svg"><img src="docs/visuals/icons/dot-light.svg" width="22" height="22" alt=""></picture> License

[MIT](LICENSE) © 2026 Hisham Sheta

---

<p align="center"><sub>Not affiliated with Anthropic or Microsoft. Claude and VS Code are trademarks of their respective owners.</sub></p>
