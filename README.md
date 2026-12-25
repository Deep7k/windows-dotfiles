# .dotfiles

My Windows setup: PowerShell 7, Windows Terminal, Neovim, Notepad++ and git. One repo, one script.

```
     _       _    __ _ _
  __| | ___ | |_ / _(_) | ___  ___
 / _` |/ _ \| __| |_| | |/ _ \/ __|
| (_| | (_) | |_|  _| | |  __/\__ \
 \__,_|\___/ \__|_| |_|_|\___||___/
```

## What's in the repo

- `Powershell/`: profile, Oh My Posh themes. Symlinked to `Documents\Powershell`.
- `windows-terminal-settings.json`: symlinked to the terminal's `settings.json`.
- `nvim/`: Lua config using the built-in `vim.pack`. Symlinked to `%LOCALAPPDATA%\nvim`.
- `gitconfig`: aliases, editor, diff and merge tools. Symlinked to `~\.gitconfig`.
- `Notepad++/`: copied to `%APPDATA%\Notepad++`, not linked.
- `optional-apps.json`: extra apps for `winget import`. Only installed if you ask.
- `docs/`: HTML docs, opened from the menu.

Terminal, Neovim and the prompt all use one color palette, which I called Steady.

## Install

You need [Git](https://git-scm.com/) and [PowerShell 7](https://github.com/PowerShell/PowerShell). Run the script from a normal PowerShell window. When a step needs admin rights (symlinks, fonts, installs) it opens one elevated window and Windows asks you to approve it. Cancel that prompt and nothing changes.

```powershell
git clone https://github.com/Deep7k/windows-dotfiles.git "$env:USERPROFILE\.dotfiles"
cd ~\.dotfiles
.\setup.ps1
```

If PowerShell refuses to run it:

```powershell
Set-ExecutionPolicy RemoteSigned -Scope CurrentUser
Unblock-File .\setup.ps1
```

## The menu

```
1. Check and install
2. Verify
3. Remove
4. Help
5. Exit
```

Option 1 installs whatever is missing and skips the rest, so you can run it again any time. It uses winget for Windows Terminal, Oh My Posh, Notepad++ and Neovim, links the config files, copies the Notepad++ settings and installs the `Terminal-Icons` and `posh-git` modules. It also asks about fonts, the optional apps, and your git name and email. If a real file is sitting where a link should go, it gets renamed to `<name>.old.<timestamp>` first.

Option 2 only reads. It prints `[ OK ]` or `[MISSING]` for each app, font, link, module and the git identity.

Option 3 deletes the links so every tool goes back to its defaults. Your Notepad++ settings are zipped into `%APPDATA%` before they're removed. It asks separately whether to uninstall the apps and modules. The `.old.*` backups stay where they are.

Option 4 opens `docs/`.

To skip the menu:

```powershell
.\setup.ps1 -Action Install -WithFonts -WithOptionalApps
.\setup.ps1 -Action Verify
.\setup.ps1 -Action Remove
```

`-WithFonts` installs CaskaydiaCove Nerd Font and JetBrains Mono. `-WithOptionalApps` imports `optional-apps.json`. With `-Action`, nothing is confirmed first, so `-Action Remove` goes straight to deleting.

## Using it

In PowerShell, `vim` and `vi` open Neovim and `npp` opens Notepad++. `iamhere` sends a harmless keystroke every so often to keep the machine awake. `dtagc` turns a copied Danbooru tag list into one comma-separated line.

Neovim uses Space as the leader. mini.nvim supplies the file explorer, picker and statusline, and which-key shows the available keys if you stop typing. The Bash and PowerShell language servers are configured but not installed, so run this once in Neovim:

```
:MasonInstall bash-language-server powershell-editor-services
```

Windows Terminal starts PowerShell 7 with the Steady scheme and CaskaydiaCove Nerd Font. Ctrl+C and Ctrl+V copy and paste. Alt+Shift+D splits the pane.

Full key lists are in `docs/`.

## Changing things

The links point into this repo, so edits apply straight away. Reload the profile with `. $PROFILE`. For a different prompt theme, change the file name on the `oh-my-posh` line in `Powershell/Microsoft.PowerShell_profile.ps1`. The other themes are in `Powershell/oh-my-posh/`.

Change the name and email in `gitconfig` before you use it.

## Credits

- [Chris Titus Tech](https://christitus.com/the-ultimate-powershell-experience/): the PowerShell setup I started from.
- [Jan De Dobbeleer](https://github.com/JanDeDobbeleer/oh-my-posh): Oh My Posh.
- [Ryan L McIntyre](https://github.com/ryanoasis/nerd-fonts): Nerd Fonts.

## License

[MIT](LICENSE)
