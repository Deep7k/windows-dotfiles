# .dotfiles

My Windows setup: PowerShell 7, Windows Terminal, Neovim, Notepad++ and git, all configured from one repo and installed with a single menu-driven script.

```
     _       _    __ _ _
  __| | ___ | |_ / _(_) | ___  ___
 / _` |/ _ \| __| |_| | |/ _ \/ __|
| (_| | (_) | |_|  _| | |  __/\__ \
 \__,_|\___/ \__|_| |_|_|\___||___/
```

## What's in here

| Path | What it is | How it's applied |
| --- | --- | --- |
| `Powershell/` | Profile, Oh My Posh themes, modules | Symlinked to `Documents\Powershell` |
| `windows-terminal-settings.json` | Windows Terminal settings and the Steady color scheme | Symlinked to the terminal's `settings.json` |
| `nvim/` | Neovim config (Lua, built-in `vim.pack`) | Symlinked to `%LOCALAPPDATA%\nvim` |
| `gitconfig` | Git aliases, editor, diff and merge tools | Symlinked to `~\.gitconfig` |
| `Notepad++/` | Notepad++ settings | Copied to `%APPDATA%\Notepad++` |
| `optional-apps.json` | Extra apps, installed through `winget import` | Opt-in |
| `docs/` | Offline HTML docs for everything above | Opens from the menu |

The Windows Terminal, Neovim and prompt themes share one color palette, called Steady.

## Install

You need [Git](https://git-scm.com/) and [PowerShell 7](https://github.com/PowerShell/PowerShell). Run it from a normal PowerShell window. Steps that need admin rights (symlinks, fonts, installs) open an elevated window and you approve the Windows UAC prompt. If you cancel the prompt, nothing is changed.

```powershell
git clone https://github.com/Deep7k/windows-dotfiles.git "$env:USERPROFILE\.dotfiles"
cd ~\.dotfiles
.\setup.ps1
```

If PowerShell blocks the script:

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

**Check and install** only does what's missing, so it's safe to run again. It installs Windows Terminal, Oh My Posh, Notepad++ and Neovim with winget, then links the config files, copies the Notepad++ settings and installs the `Terminal-Icons` and `posh-git` modules. It asks whether you also want the fonts and the optional apps, and whether to set your git name and email. If a real file is already where a link should go, it's renamed to `<name>.old.<timestamp>` first.

**Verify** changes nothing. It prints `[ OK ]` or `[MISSING]` for every app, font, link and module.

**Remove** deletes all the links so each tool goes back to its default config. Your Notepad++ settings are zipped to `%APPDATA%` and then removed. It will also offer to uninstall the apps and modules, but only if you say yes. Old `.old.*` backups are left where they are.

**Help** opens the HTML docs in `docs/`.

### Skipping the menu

```powershell
.\setup.ps1 -Action Install -WithFonts -WithOptionalApps
.\setup.ps1 -Action Verify
.\setup.ps1 -Action Remove
```

`-WithFonts` installs CaskaydiaCove Nerd Font and JetBrains Mono. `-WithOptionalApps` imports `optional-apps.json`.

## Day to day

**PowerShell.** Oh My Posh prompt, Emacs-style line editing, history-based suggestions, and tab completion for `winget` and `az`. `vim` and `vi` open Neovim, and `npp` opens Notepad++. There are two small helper functions too: `iamhere` keeps the machine awake by sending a harmless keystroke, and `dtagc` turns a copied Danbooru tag list into a comma-separated line.

**Neovim.** Space is the leader key. Mini.nvim handles the file explorer, picker and statusline, gitsigns covers git, and which-key shows available keys when you pause. Bash and PowerShell language servers are set up but not installed. Run this once inside Neovim:

```
:MasonInstall bash-language-server powershell-editor-services
```

**Windows Terminal.** PowerShell 7 is the default profile, with the Steady scheme and CaskaydiaCove Nerd Font. `Ctrl+C` and `Ctrl+V` copy and paste, and `Alt+Shift+D` splits the pane.

The full key lists are in `docs/`, or run `.\setup.ps1` and pick Help.

## Making it yours

Edit the files in the repo, since the symlinks mean changes apply right away. Reload the PowerShell profile with `. $PROFILE`. To switch the prompt theme, change the file name in the `oh-my-posh` line of `Powershell/Microsoft.PowerShell_profile.ps1`. Other themes are in `Powershell/oh-my-posh/`.

Before using this as-is, change the name and email in `gitconfig`.

## Credits

- [Chris Titus Tech](https://christitus.com/the-ultimate-powershell-experience/) for the PowerShell setup that got me started.
- [Jan De Dobbeleer](https://github.com/JanDeDobbeleer/oh-my-posh) for Oh My Posh.
- [Ryan L McIntyre](https://github.com/ryanoasis/nerd-fonts) for Nerd Fonts.

## License

[MIT](LICENSE)
