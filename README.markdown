![Cover](./cover.png)

# Hefgi's Dotfiles — ⚡️ Dev Setup

This repository contains my configuration files and setup scripts for a macOS development environment using iTerm2 + Zsh + Oh My Zsh + Powerlevel10k + pi + Claude Code, tailored for **TypeScript / Node.js / React / React Native** *and* **Python** engineers of the AI era.

---

## 📋 Table of Contents
- [🎯 Goals](#goals)
- [🛠 Prerequisites](#prerequisites)
- [🧰 Setup](#setup)
  - [✅ Installation Steps](#installation-steps)
  - [🔐 1Password SSH & Commit Signing](#1password-ssh--commit-signing)
  - [🎨 Styling: Solarized everywhere](#styling-solarized-everywhere)
- [📚 Usage](#usage)
  - [🧪 Dev Env](#dev-env)
    - [TypeScript / Node / React / React Native](#typescript-node-react-react-native)
    - [Python](#python)
    - [IDE / Text Editors](#ide-text-editors)
  - [🤖 pi](#pi)
  - [🧩 Skills](#skills)
  - [🤖 Claude Code](#claude-code)
  - [🔖 Aliases](#aliases)
  - [🛠 Tooling: cool stuff to use](#tooling-cool-stuff-to-use)
- [❤️ Acknowledgments](#acknowledgments)

---

## 🎯 Goals
- Fully declarative via Homebrew Bundle (`Brewfile`)
- Minimal manual setup steps
- iTerm2 + Zsh shell setup optimized for developer productivity
- Powerlevel10k prompt theme
- Essential Zsh plugins: autosuggestions, fast syntax-highlighting
- Support for both TS/Node/React stack *and* Python dev stack

---

## 🛠 Prerequisites
- macOS (Zsh is default shell)
- Everything else (Claude Code, Homebrew, 1Password, Oh My Zsh) is installed in the steps below

---

## 🧰 Setup
**Warning**: If you want to give these dotfiles a try, you should first fork this repository, review the code, and remove things you don't want or need. Don't blindly use my settings unless you know what that entails. Use at your own risk!

### ✅ Installation Steps
1. **Install Claude Code first** with the native installer (not Homebrew, so it auto-updates). It needs no dependencies, so you can then ask it to run the rest of these steps:
   ```bash
   curl -fsSL https://claude.ai/install.sh | bash
   ```
   Don't link `~/.claude` to this repo yet: its hooks call tools installed by later steps, so linking is the last step.
2. **Install Homebrew** (this also installs the Xcode command line tools), see [brew.sh](https://brew.sh/)
   ```bash
   /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
   eval "$(/opt/homebrew/bin/brew shellenv)"   # until .zshrc is linked
   ```
3. **Install 1Password** (app + CLI). Commit signing and restoring secrets depend on it.
   ```bash
   brew install --cask 1password 1password-cli
   ```
   Sign in, then in 1Password → Settings → Developer, turn on **Use the SSH agent** and **Integrate with 1Password CLI**. See [1Password SSH & Commit Signing](#1password-ssh--commit-signing).
4. **Clone this repo**
   ```bash
   git clone https://github.com/hefgi/dotfiles.git ~/dotfiles
   cd ~/dotfiles
   ```
5. **Install everything via Brewfile**
   ```bash
   brew trust hefgi/tap getsentry/tools hashicorp/tap   # third-party taps (suivi, sentry, terraform); Homebrew refuses untrusted taps
   brew bundle --file=Brewfile
   ./scripts/register-fonts.sh   # cask fonts can stay unregistered on a fresh Mac; run it on the Mac itself, not over SSH
   ```
   **Install tools built from source with cargo** (`rust` comes from the Brewfile):
   ```bash
   # recif: Claude Code profile switcher (https://github.com/hefgi/recif)
   cargo install --git https://github.com/hefgi/recif --root ~/.local
   codesign --force --sign - ~/.local/bin/recif   # macOS: re-sign after install
   ```
6. **Install Oh My Zsh** without letting it touch `.zshrc`
   ```bash
   RUNZSH=no KEEP_ZSHRC=yes sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
   ```
7. **Symlink configuration files**
   ```bash
   ln -sf ~/dotfiles/.zshrc ~/.zshrc   # -f: replaces the template Oh My Zsh writes when there was no .zshrc
   ln -s ~/dotfiles/.zprofile ~/.zprofile
   ln -s ~/dotfiles/.gitconfig ~/.gitconfig
   ln -s ~/dotfiles/.vimrc ~/.vimrc
   ln -s ~/dotfiles/.p10k.zsh ~/.p10k.zsh
   mkdir -p ~/.config/git ~/.config/herdr
   ln -s ~/dotfiles/.config/git/ignore ~/.config/git/ignore          # global gitignore
   ln -s ~/dotfiles/.config/herdr/config.toml ~/.config/herdr/config.toml
   mkdir -p ~/Library/Application\ Support/Code/User
   ln -s ~/dotfiles/vscode/settings.json ~/Library/Application\ Support/Code/User/settings.json
   mkdir -p ~/Library/Application\ Support/iTerm2/DynamicProfiles   # iTerm2 profile: Solarized Dark, MesloLGS NF
   ln -s ~/dotfiles/iterm2/profile.json ~/Library/Application\ Support/iTerm2/DynamicProfiles/dotfiles.json
   defaults write com.googlecode.iterm2 "Default Bookmark Guid" dotfiles-solarized-dark   # make it the default (quit iTerm2 first)
   ```
8. **Copy pi configuration** (not symlinked — pi writes runtime data here)
   ```bash
   cp -r ~/dotfiles/.pi ~/.pi
   herdr integration install pi
   ```
9. **Restore machine-local files from 1Password**
   Files that are not tracked here are stored in 1Password as Documents tagged `dotfiles`, titled `dotfiles: <path>`. List them with `op item list --tags dotfiles`, then:
   ```bash
   mkdir -p ~/.ssh && chmod 700 ~/.ssh
   op document get "dotfiles: ~/.zshrc.local" --out-file ~/.zshrc.local
   op document get "dotfiles: ~/.gitconfig.local (user + includes)" --out-file ~/.gitconfig.local
   op document get "dotfiles: ~/.ssh/config" --out-file ~/.ssh/config
   op document get "dotfiles: ~/.ssh/allowed_signers" --out-file ~/.ssh/allowed_signers
   op document get "dotfiles: ~/.pi/web-search.json" --out-file ~/.pi/web-search.json --force   # replaces the template
   op document get "dotfiles: ~/.pi/agent/auth.json" --out-file ~/.pi/agent/auth.json
   ```
   `~/.claude/settings.local.json` is restored in the last step, once `~/.claude` is linked.
10. **Configure Git identity**
    `~/.gitconfig` is a symlink to this repo, so don't use `git config --global` (it would write into the repo). Name, email and signing key live in `~/.gitconfig.local`, which `.gitconfig` includes and git does not track. Skip this if you restored it in step 9.
    ```ini
    # ~/.gitconfig.local
    [user]
    	name = Your Name
    	email = you@example.com
    	signingkey = ssh-ed25519 AAAA...   # public key from 1Password

    # work machine: use the work email for repos under ~/work/
    [includeIf "gitdir:~/work/"]
    	path = ~/.gitconfig.work
    ```
    ```ini
    # ~/.gitconfig.work
    [user]
    	email = you@work.example.com
    ```
11. **Machine-local shell config**
    Anything specific to one machine (work aliases, tools you rarely use) goes in `~/.zshrc.local`, which `.zshrc` sources and git does not track. For example, add recif profile aliases there with `recif add <name> --alias --rc ~/.zshrc.local`.
    The terminal greeting shows the Mac's local hostname ("Bonjour fja - atlas!"). Change it in System Settings → General → Sharing, or with `sudo scutil --set LocalHostName atlas`.
    Keep secrets such as API keys out of tracked files: load them in `~/.zshrc.local` from 1Password, e.g. `export EXA_API_KEY="$(op read "op://<vault>/<item>/<field>")"`.

12. **Reload your shell**
    ```bash
    source ~/.zshrc
    ```
13. **Configure Powerlevel10k** (optional: `.p10k.zsh` from step 7 already has my prompt; run this only to change it)
    ```bash
    p10k configure
    ```

14. **Install last stable Node Version** (the skills install in the next step uses `npx`)
    ```bash
    nvm install --lts
    nvm alias default 'lts/*'
    ```
15. **Link Claude Code config (last)**
    `settings.json` hooks call `rtk`, `bd`, `suivi`, herdr and abtop scripts, so link it only now. Quit Claude Code first; your login is kept in the macOS Keychain.
    ```bash
    mv ~/.claude ~/.claude.bak && ln -s ~/dotfiles/.claude ~/.claude
    op document get "dotfiles: ~/.claude/settings.local.json" --out-file ~/.claude/settings.local.json
    ```
    **Install agent integrations** (they write their own hook scripts into `~/.claude`, so run them after the link; `settings.json` already points at them, so abtop's "statusLine already configured" warning is expected):
    ```bash
    herdr integration install claude
    abtop --setup
    rtk init -g   # writes ~/.claude/RTK.md, which CLAUDE.md loads with @RTK.md
    ```
    **Install agent skills** from the [skills.sh](https://skills.sh) lock file (`.agents/.skill-lock.json`), for Claude Code, pi and the other agents it lists:
    ```bash
    ~/dotfiles/scripts/install-skills.sh
    ```
    Then reopen Claude Code.

### 🔐 1Password SSH & Commit Signing
The `.gitconfig` is preconfigured for SSH commit signing via 1Password. To set it up:

1. Install 1Password and add an SSH key (step 3 above)
2. Enable the 1Password SSH agent — see [1Password SSH docs](https://developer.1password.com/docs/ssh/)
3. Set `user.signingkey` in `~/.gitconfig.local` (step 10 above) to the public key from 1Password

Once configured, all commits will be automatically signed.

### 🎨 Styling: Solarized everywhere
I use the [Solarized](https://ethanschoonover.com/solarized/) Dark palette across tools for visual consistency.
Set Solarized Dark in:
- iTerm2: the "Dotfiles" profile from `iterm2/profile.json` (linked in step 7) already has it. and is set as the default there
- VS Code: Install this [package](https://marketplace.visualstudio.com/items?itemName=ryanolsonx.solarized) and select Solarized Dark
- Vim: Follow installation instruction [here](https://github.com/altercation/vim-colors-solarized?tab=readme-ov-file#option-2-pathogen-installation-recommended)
- Sublime Text → Preferences → Color Scheme → Solarized Dark
- Xcode → Preferences → Fonts & Colors → Solarized Dark

---

## 📚 Usage
### 🧪 Dev Env

#### TypeScript / Node / React / React Native
Use `nvm` for Node.js version management and Use `npm` and/or `yarn` for package management.

#### Python
Use `pyenv` to manage Python versions and use `pipenv` for virtual environments and dependencies.

#### AI
pi, Claude Code, and Cursor installed by default.

#### IDE
Use VSCode and Cursor as main IDEs.
Use Xcode for iOS Development.

#### Text Editors
Use Vim for terminal editing and Sublime Text for GUI editing.

### 🤖 pi
pi configuration is tracked in `.pi/`:
- **`agent/settings.json`** — packages, default provider/model, and theme (pi installs the listed packages itself)
- **`agent/models.json`** — custom providers and models
- **`agent/AGENTS.md`** — global agent instructions (e.g. prefer Brew, use tmux)
- **`agent/extensions/`** — `suivi.js` (time tracking) and the pi-rtk-optimizer config. herdr's extension comes from `herdr integration install pi`
- **`web-search.json`** — template for web search API keys (Exa + Gemini)

The `.pi/` directory is **not symlinked**: it's meant to be copied, since pi writes runtime data (sessions, logs, auth) to `~/.pi`.

### 🧩 Skills
Skills are managed with [skills.sh](https://skills.sh) (`npx skills add <repo> -g`). Only the lock file is tracked: `.agents/.skill-lock.json` lists every global skill and the repo it comes from, and `scripts/install-skills.sh` reinstalls them all (`npx skills install` only restores project lock files). After adding or removing a skill, copy the lock file back:
```bash
cp ~/.agents/.skill-lock.json ~/dotfiles/.agents/.skill-lock.json
```

**Setup after copying `.pi/` to `~/.pi`:**
1. **Configure web search API keys** in `~/.pi/web-search.json`:
   - Get an Exa API key from [exa.ai](https://exa.ai)
   - Get a Gemini API key from [Google AI Studio](https://aistudio.google.com)
2. **Configure your default model & provider** in `~/.pi/agent/settings.json`:
   - `defaultProvider` — e.g. `kimi-coding`, `anthropic`, `openai`
   - `defaultModel` — e.g. `k2p6`, `claude-sonnet-4-5`, `gpt-4o`

### 🤖 Claude Code
Global Claude Code configuration is tracked in `.claude/`:
- **`CLAUDE.md`** — global instructions applied across all projects (commit conventions, package manager preferences, etc.)
- **`settings.json`** — shared permissions, environment variables, and defaults
- **`settings.local.json`** — machine-specific overrides (not meant to be shared as-is)
- **`hooks/notify.sh`** — macOS notification hook for task completion alerts
- Hooks call `rtk`, `bd` (beads), `suivi` and [herdr](https://herdr.dev)'s `hooks/herdr-agent-state.sh`; the status line runs `abtop-statusline.sh`. These scripts and `RTK.md` are generated by `herdr integration install claude`, `abtop --setup` and `rtk init -g` (step 15), not tracked here
- **`skills/`** — installed by `scripts/install-skills.sh`, not tracked here

The last setup step links `~/.claude` to the repo, so all Claude Code config stays in sync.

### 🔖 Aliases
- `git logx` → prints a pretty, colored Git log graph with recent 20 commits.
- `git tree` → shows a nice history tree view of the repository - good terminal alternative to GitX GUI
- `ll` → quick shortcut for `ls -la` to list all files in detail (use `eza` instead if installed).
- `python` → always invokes `python3` (from Homebrew) so you don't have to type `python3`.
- `pip` → always uses `pip3`, so you install packages for Python 3 by default.
- `bat` → aliased to `cat` if installed (modern replacement with syntax highlighting).
- `eza` → aliased to `ls` if installed (modern replacement with icons and Git status).
- `yazi` → aliased to `open` for quick terminal file browsing.

### 🛠 Tooling: cool stuff to use
All installed by the Brewfile.

- `yazi` – fast terminal file manager with previews
- `bat` – modern `cat` replacement with syntax highlighting, Git integration
- `fzf` – fuzzy finder for files, history, Git branches
- `eza` – modern `ls` replacement (icons, Git status)
- `z` (or `zoxide`) – quickly jump between frequently used directories
- `GitX` – macOS GUI Git client for visual source-control management - good GUI alternative to `git tree`
---

## ❤️ Acknowledgments
- [iTerm2](https://github.com/gnachman/iTerm2) - Terminal
- [Oh My Zsh](https://github.com/ohmyzsh/ohmyzsh) – Zsh configuration framework
- [Powerlevel10k](https://github.com/romkatv/powerlevel10k) – Zsh prompt theme
- [Solarized Dark theme](http://ethanschoonover.com/solarized) - Precision color palette
- Zsh plugin: [zsh-autosuggestions](https://github.com/zsh-users/zsh-autosuggestions), [fast-syntax-highlighting](https://github.com/zdharma-continuum/fast-syntax-highlighting)
