# 📋 System Tweaks, Custom Commands & Revert Guide

This document tracks system configurations, power management tweaks, window management fixes, and environment changes made to this macOS setup. For each change, the rationale, command ran, and exact steps to revert back to original system defaults are documented.

---

## 📑 Table of Contents
1. [🔋 Power Management & Overnight Battery (DarkWake)](#1--power-management--overnight-battery-darkwake)
2. [🪟 Yabai & SKHD Window Management](#2--yabai--skhd-window-management)
3. [🧵 Tmux Session Save & Restore (Resurrect / TPM)](#3--tmux-session-save--restore-resurrect--tpm)
4. [📦 Node, pnpm & Neovim LSP Environment](#4--node-pnpm--neovim-lsp-environment)
5. [⚡ Shell Startup Optimization (Zsh & Fish)](#5--shell-startup-optimization-zsh--fish)
6. [🌙 Raycast Sleep & Wake Automation](#6--raycast-sleep--wake-automation)
7. [📐 Raycast Notion LaTeX & Markdown Clipboard Cleaner](#7--raycast-notion-latex--markdown-clipboard-cleaner)
8. [⌨️ Neovim: Clean Tabline, Prefix Keymaps, Harpoon, Snacks Explorer & Bottom Terminal](#8--neovim-clean-tabline-prefix-keymaps-harpoon-snacks-explorer--bottom-terminal)
9. [🛡️ Raycast Sleep: Quit LuLu & Lingering `agy` Processes](#9--raycast-sleep-quit-lulu--lingering-agy-processes)
10. [☕ Doom Emacs: Java LSP (`lsp-java` + JDT.LS) & Clipboard Isolation](#10--doom-emacs-java-lsp-lsp-java--jdtls--clipboard-isolation)
11. [🎨 Doom Emacs: Tree-sitter Highlighting & Zero-Padding `vterm`](#11--doom-emacs-tree-sitter-highlighting--zero-padding-vterm)
12. [🐟 Fish: Guard Tide `kubectl` Prompt Item & Add OrbStack `PATH`](#12--fish-guard-tide-kubectl-prompt-item--add-orbstack-path)

---

## 1. 🔋 Power Management & Overnight Battery (DarkWake)

### Problem
Overnight sleep logs showed **47 DarkWakes** between 11:00 PM and 7:00 AM (waking every 10–15 minutes). The Wi-Fi/Bluetooth hardware (`wifibt SMC.OutboxNotEmpty`) was repeatedly waking the CPU and radios while the lid was closed to maintain push notification sockets (`TCPKeepAlive=active`) and Power Nap background tasks, resulting in 5%–15%+ unexpected overnight battery drain.

### Applied Commands (Battery Mode Only)
```bash
# 1. Disable TCP keep-alive during sleep while on battery power
sudo pmset -b tcpkeepalive 0

# 2. Disable Power Nap while on battery power
sudo pmset -b powernap 0
```
*(macOS displays an informational warning that Find My Mac offline tracking and FaceTime rings will not occur while asleep on battery; when the lid is opened, network connections resume in <1s).*

### How to Check Current Status
```bash
pmset -g custom
pmset -g log | grep "DarkWake from" | tail -n 20
```

### How to Revert
To restore macOS default behavior (wake every 15 min for push notifications on battery):
```bash
sudo pmset -b tcpkeepalive 1
sudo pmset -b powernap 1
```
Or reset all power management settings to Apple factory defaults:
```bash
sudo pmset restoredefaults
```

---

## 2. 🪟 Yabai & SKHD Window Management

### Problems Solved
1. **Herdr Auto-Launch on `cmd + 1`**: `skhdrc` had an unconditional `osascript -e 'tell application "Herdr" to activate'` which launched Herdr on macOS whenever closed.
2. **Terminal Tab Split / Blank Space Bug**: Opening new tabs (`Cmd + T`) in `Terminal.app` on Space 1 split the window and left ghost blank halves due to BSP incompatibility with native macOS tab merging and `Stats.app` popups being tiled.
3. **Focus Lost to Brave Browser**: Switching from Brave (Space 2) to Space 1 failed to transfer macOS keyboard focus to terminal emulators.
4. **Window Float Toggle**: Added an ergonomic floating toggle shortcut using the `cmd` modifier.
5. **Finder Interfering on Other Workspaces**: Finder windows had no routing rule in `yabairc`, allowing windows to spawn on Space 2 or 3 and stay open when switching away from Space 4.
6. **Time Out Routing to Workspace 10**: Pinned `Time Out` permanently to Workspace 10 (`space=10`), with full keyboard navigation (`cmd - 0` to focus space 10, `cmd + shift - 0` to send window to space 10).
7. **IDE & Code Editor Routing to Workspace 3**: Unified and pinned all IDEs (VS Code, Antigravity, Zed, Cursor, Windsurf, Xcode, JetBrains suite, Sublime Text) to Workspace 3 (`space=3`).

### Changes Made
* **`skhd/.config/skhd/skhdrc`**:
  - Reverted `cmd - 1` to standard: `yabai -m space --focus 1`.
  - Added centered floating toggle:
    ```sh
    cmd + shift - space : yabai -m window --toggle float --grid 4:4:1:1:2:2
    ```
  - Added Workspace 10 focus and window transfer shortcuts:
    ```sh
    cmd - 0 : yabai -m space --focus 10
    cmd + shift - 0 : yabai -m window --space 10
    ```
* **`yabai/.config/yabai/yabairc`**:
  - Set Workspace 1 to `stack` layout (`yabai -m space 1 --layout stack`), matching Spaces 2–5. Prevents `Cmd + T` from triggering BSP screen splitting.
  - Added dedicated Finder rules pinning Finder windows strictly to Workspace 4 and following focus, while keeping file operation dialogs floating:
    ```bash
    yabai -m rule --add app="^Finder$" title="(Co(py|mpleting)|Move|Progress|Info)" manage=off
    yabai -m rule --add app="^Finder$" subrole="^AXDialog$" manage=off
    yabai -m rule --add app="^Finder$" space=^4
    ```
  - Added shared window routing helper (`route_app.sh`) plus dedicated Finder activation router (`route_finder.sh`) and signal (`event=application_activated app="^Finder$"`): Sweeps any misplaced Finder window back to Workspace 4 and switches view to Workspace 4 when clicked in Dock.
  - Enabled native macOS Space auto-switching on activation: `defaults write -g AppleSpacesSwitchOnActivate -bool true`.
  - Routed `Time Out` to Space 10 and enforced Space 10 / Space 3 pinning via `window_created`, `window_focused`, `application_visible`, and `application_activated` signals (so unhidden or asynchronously created windows stay on their spaces):
    ```bash
    yabai -m rule --add app="^Time Out$" space=10
    yabai -m rule --add app="^[Ee]macs.*$" space=3
    ```
  - Routed all IDEs and Code Editors to Workspace 3:
    ```bash
    yabai -m rule --add app="^[Aa]ntigravity.*$" space=3
    yabai -m rule --add app="^(Code|Visual Studio Code|Code - Insiders|VSCodium)$" space=3
    yabai -m rule --add app="^(Cursor|Windsurf|Trae|Positron)$" space=3
    yabai -m rule --add app="^Zed.*$" space=3
    yabai -m rule --add app="^Xcode$" space=3
    yabai -m rule --add app="^(IntelliJ IDEA.*|OpenIDEA|PyCharm.*|WebStorm|CLion|Rider|DataGrip|GoLand|PhpStorm|RubyMine|Android Studio|RustRover|Fleet)$" space=3
    yabai -m rule --add app="^(Sublime Text|Nova|Eclipse)$" space=3
    yabai -m rule --add app="^[Ee]macs.*$" space=3
    ```
  - Added `manage=off` rules for `Stats` and `universalAccessAuthWarn`.
  - Routed `space_changed` signal to `~/.config/yabai/focus_space.sh "$YABAI_SPACE_INDEX"`.
* **Dock Cleanup**: Cleared conflicting manual macOS space assignments (`defaults delete com.apple.spaces "app-bindings" && killall Dock`).
* **`yabai/.config/yabai/focus_space.sh`**:
  - Dedicated script that safely focuses the active window and makes its application frontmost via System Events *only if the application is currently running*.

### How to Restart Services
```bash
yabai --restart-service && skhd --restart-service
```
*(Note: If yabai is stopped, restart via `yabai --start-service` or `yabai --stop-service 2>/dev/null; yabai --start-service`).*

### How to Revert
1. In `skhd/.config/skhd/skhdrc`, comment out or remove line:
   ```sh
   # cmd + shift - space : yabai -m window --toggle float --grid 4:4:1:1:2:2
   ```
2. In `yabai/.config/yabai/yabairc`, change `yabai -m space 1 --layout stack` back to `bsp`.
3. Restart yabai and skhd: `yabai --restart-service && skhd --restart-service`.

---

## 3. 🧵 Tmux Session Save & Restore (Resurrect / TPM)

### Problem
Pressing Prefix (`Ctrl + t`) then `Ctrl + s` or `Ctrl + r` did nothing. Tmux Plugin Manager (`tpm`) was not cloned on the system, plugins (`tmux-resurrect`, `tmux-continuum`, `tmux-sensible`) were never installed, and `.tmux.conf` had a typo (`@ressurect-strategy-nvim`).

### Changes Made
1. Cloned TPM:
   ```bash
   git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm
   ln -s ~/.tmux/plugins ~/.config/tmux/plugins
   ```
2. Installed plugins via TPM installer:
   ```bash
   ~/.tmux/plugins/tpm/bin/install_plugins
   ```
3. In `tmux/.tmux.conf`:
   - Corrected typo: `@resurrect-strategy-nvim 'session'`.
   - Updated TPM run path to standard `run '~/.tmux/plugins/tpm/tpm'`.
   - Sourced config: `tmux source-file ~/.tmux.conf`.

### Keybindings
* **Save session**: `Ctrl + t` then `Ctrl + s` (status bar displays `"Saving session..."`).
* **Restore session**: `Ctrl + t` then `Ctrl + r` (status bar displays `"Restoring session..."`).

### How to Revert
To remove TPM and all saved session data:
```bash
rm -rf ~/.tmux/plugins ~/.tmux/resurrect ~/.config/tmux/plugins
tmux kill-server
```

---

## 4. 📦 Node, pnpm & Neovim LSP Environment

### Problem
`zsh` and `fish` reported `pnpm: command not found` after system restarts, and Neovim language servers (`tailwindcss`, `ts_ls`, `emmet_language_server`) failed with exit code 127 (command not found).

### Changes Made
* **`zsh/.zshrc`**: Added persistent exports for `PNPM_HOME` and local binary directories:
  ```bash
  export PNPM_HOME="$HOME/.local/share/pnpm"
  export PATH="$PNPM_HOME:$HOME/.local/bin:$PATH"
  ```
* **`fish/.config/fish/config.fish`**: Added equivalent path entries to fish path array:
  ```fish
  set -gx PNPM_HOME "$HOME/.local/share/pnpm"
  fish_add_path $PNPM_HOME $HOME/.local/bin
  ```

### How to Revert
Remove the `PNPM_HOME` and path exports from `zsh/.zshrc` and `fish/.config/fish/config.fish`.

---

## 5. ⚡ Shell Startup Optimization (Zsh & Fish)

### Changes Made
* **Zsh**: Adopted pure DIY configuration (Option A) with zero third-party plugin managers (e.g. Oh-My-Zsh). Uses daily-cached `compinit`, lazy-loaded NVM (`nvm() { unset -f nvm; [ -s "$NVM_DIR/nvm.sh" ] && . "$NVM_DIR/nvm.sh"; nvm "$@"; }`), and standalone Git aliases. Startup latency reduced to **~70–80ms**.
* **Fish**: Migrated traditional function wrappers to native Fish abbreviations (`abbr`) for zero runtime function overhead and instant expansion. Startup latency reduced to **~8–15ms**.
* **Ghostty**: Configured as the primary terminal emulator with native macOS tabbing, GPU rendering, and clean font typography.

### How to Test Startup Speed
```bash
# Fish (target: ~8-15ms)
time fish -i -c exit

# Zsh (target: ~70-80ms)
time zsh -i -c exit
```

---

## 6. 🌙 Raycast Workflow Automation (Sleep, Wake & Quit All)

### Problem & Goal
The sleep script was keeping terminal emulators (Ghostty/Terminal/iTerm2) open, leaving stray windows and active processes. Furthermore, Ghostty prompted with a modal confirmation dialog ("Terminate running processes?") whenever a background tool or `tmux` session was running, causing the sleep script to block until manually dismissed.

The user workflow uses **Herdr** on Space 1 and requires that **everything except Finder** terminates cleanly before sleep or when resetting work sessions without manual prompts, while preserving background tmux sessions.

### Changes Made
* **`ghostty/.config/ghostty/config`**:
  - Added `confirm-close-surface = false`: Allows Ghostty to close instantly without prompting for confirmation.
  - Symlinked `~/Library/Application Support/com.mitchellh.ghostty/config.ghostty` and `config` to `~/.config/ghostty/config` to eliminate macOS config shadowing.
  - Background `tmux` sessions remain completely intact because the `tmux` daemon runs detached from the terminal window client.
* **`zsh/.zshrc` & `fish/.config/fish/config.fish`**:
  - Automatically attaches to an existing `tmux` session if present on Ghostty startup (`tmux has-session 2>/dev/null && tmux attach-session`).
* **`raycast/.local/bin/raycast-quit-all.sh`**:
  - Standalone Raycast script command ("Quit All") to gracefully quit all open GUI applications except Finder without putting the Mac to sleep or toggling Bluetooth. Detaches active tmux clients safely.
* **`raycast/.local/bin/raycast-sleep.sh`**:
  - Added `tmux detach-client -a`: Detaches all active tmux clients before requesting GUI apps to exit, ensuring terminal surfaces are idle.
  - Excluded list narrowed to strictly `{"Finder", "Raycast"}` (`com.apple.finder`, `com.raycast.macos`).
  - All running GUI applications (Herdr, Brave Browser, VS Code, Time Out, Spotify, etc.) are gracefully closed via AppleScript before entering sleep.
  - Bluetooth is powered off via `blueutil --power 0` to prevent connected peripherals (like Bluetooth mice) from waking the Mac.
  - Sleep is triggered via `/usr/bin/pmset sleepnow`.
* **`raycast/.local/bin/raycast-wakeup.sh`**:
  - Restores Bluetooth (`blueutil --power 1`).
  - Launches primary workflow apps: `Brave Browser` (Workspace 2), `Herdr` (Workspace 1), `Time Out` (Workspace 10), and `Stats` (Menu Bar).

### How to Revert
To keep additional applications open during sleep (e.g., Ghostty or Terminal):
1. In `raycast/.local/bin/raycast-sleep.sh`, add application names to `excludedNames` (e.g. `set excludedNames to {"Finder", "Raycast", "Ghostty"}`).
2. In `raycast/.local/bin/raycast-wakeup.sh`, adjust the `open -a` commands.

---

## 7. 📐 Raycast Notion LaTeX & Markdown Clipboard Cleaner

### Problem & Goal
Pasting raw Markdown and LaTeX math copied from ChatGPT or Gemini into Notion frequently breaks equation rendering:
* Display math formatted as `\[ ... \]` or inside code blocks (` ```latex `) is pasted as raw text or standard code blocks instead of Notion's native equation blocks.
* Inline equations formatted as `\( ... \)` are ignored by Notion.
* Notion requires inline equations to have no leading or trailing whitespace inside the dollar signs (`$x$` renders, but `$ x $` fails).
* Currency expressions (e.g. `$50 and $100`) must be safely preserved and not mistaken for math.

### Solution
Created `raycast/.local/bin/raycast-clean-latex.sh`, a standalone Raycast script command (`Clean LaTeX for Notion`) designed for instant, single-hotkey execution.

#### Features
1. **Zero-Latency Regex Engine (< 5ms)**:
   - Converts `\[ ... \]` to Notion-native display equations (`$$\n...\n$$`) with proper blank line spacing.
   - Converts `\( ... \)` and `$ ... $` with spaces to trimmed `$formula$`.
   - Converts ```` ```latex ```` / ```` ```math ```` blocks into Notion display equation blocks.
   - Protects non-math code blocks (Python, JS, Shell) so code with `$` or brackets is untouched.
   - Preserves currency values like `$50`.
   - Decodes common HTML entities (`&nbsp;`, `&lt;`, `&gt;`, `&amp;`, `&times;`, etc.).
2. **Local AI Repair Fallback (LM Studio / MLX / Ollama)**:
   - Automatically detects syntax corruption (mismatched `\begin` / `\end` environments, unbalanced `\left` / `\right` delimiters).
   - If corrupted or if triggered with `--ai`, it connects to local OpenAI-compatible endpoints (`localhost:1234` for LM Studio/MLX or `localhost:11434` for Ollama) with a 3.5s timeout.
   - Falls back gracefully to the regex-cleaned text if local servers are offline.
3. **Raycast Compact HUD Feedback**:
   - Displays a clean toast notification: e.g. `✅ Notion LaTeX (1 block, 2 inline)`.

### How to Use & Bind Hotkey
1. Open **Raycast Settings** (`Cmd + ,`) $\rightarrow$ **Extensions** $\rightarrow$ **Scripts**.
2. Find **Clean LaTeX for Notion**.
3. Assign a global hotkey (e.g. `Cmd + Shift + V` or `Hyper + N`).
4. **Workflow**:
   - Copy any markdown/math from ChatGPT or Gemini (`Cmd + C`).
   - Hit your assigned Raycast hotkey.
   - Paste directly into Notion (`Cmd + V`). All equations render natively.

### CLI Testing
```bash
# Test inline and display math cleaning
./raycast/.local/bin/raycast-clean-latex.sh --test "Inline: \( x^2 \) and display: \[ \int_0^1 f(x) dx \]"
```

---

## 8. ⌨️ Neovim: Clean Tabline, Prefix Keymaps, Harpoon, Snacks Explorer & Bottom Terminal

> **Git status:** Committed and pushed to `origin/macos` in commit `27aac19` (`fix(nvim): clean tabline with icons, fix prefix delays, harpoon, snacks explorer, and bottom terminal`).

### Problems Solved
1. **Laggy `<leader>tn` and prefix-key delays:** `<leader>tn` (`tabnew`) was a prefix of `<leader>tnt` (`tabnew %`), causing Neovim to stall for the default `timeoutlen` (`1000ms`) on every `<leader>tn`. Similar prefix conflicts existed across `<leader>tw`/`twq`, `<leader>tq`/`tqa`, `<leader>th`/`ths`, `<leader>a`/`ast`, `<leader>f`/`fp`, `<leader>s`/`sm`, `<leader>x`/`xw`..., `<leader>l`/`lx`/`lg`, and `<leader>d`/`dB`/`db`/`dc`.
2. **Cluttered Top Tabline:** Neovim's default `tabline` displayed shortened directory paths (e.g. `~/d/n/.c/n/a/f/python.lua`) without file icons.
3. **Harpoon `<C-e>` closing immediately & non-working bindings:**
   - `auto-save.nvim` (`debounce_delay = 135ms`) auto-saved *all* modifiable buffers on `TextChanged`, including Harpoon's menu buffer (`buftype = "acwrite"`), which triggered Harpoon's `BufWriteCmd` autocmd and immediately closed the menu right after opening.
   - `harpoon.lua` used Harpoon v1's `global_settings` table instead of Harpoon v2's `settings` table, so `save_on_toggle` was ignored.
   - `<C-i>` was shadowed by `<Tab>` (`:tabnext`) in terminal Neovim, and `<C-S-P>` / `<C-S-N>` were collapsed by `tmux` without `extended-keys`.
4. **Sidebar Tree Explorer & `oil.nvim` coexistence:** Needed a VS Code-style tree explorer on `<leader>-` via `snacks.nvim`, removing `nvim-tree`, while keeping `oil.nvim` as the `-` directory editor.
5. **Bottom Terminal on `<leader>/`:** `<leader>/` (`<space>/`) previously opened a centered floating terminal instead of a VS Code-style bottom horizontal split.

### Changes Made (12 files in `nvim/.config/nvim/`)
* **Custom Tabline (`nvim/.config/nvim/lua/sethy/core/tabline.lua`, required from `core/init.lua`)**:
  - Sets `vim.o.tabline = "%!v:lua.CustomTabline()"`.
  - Displays `tab_number + colored nvim-web-devicons icon + filename` (plus `[+]` when modified) for each tab, with special handling for `oil://` and `terminal` buffers and a `ColorScheme` autocmd to refresh icon background highlights.
* **Prefix-Conflict Keymap Cleanup (0 normal-mode `<Space>` prefix conflicts remaining)**:

| Old Keymap | New Keymap | Action | File |
| --- | --- | --- | --- |
| `<leader>tnt` | `<leader>tN` | Open current buffer in new tab (`tabnew %`) | `lua/sethy/core/keymaps.lua` |
| `<leader>twq` | `<leader>tW` | `:wq!` | `lua/sethy/core/keymaps.lua` |
| `<leader>tqa` | `<leader>tQ` | `:qa!` | `lua/sethy/core/keymaps.lua` |
| `<leader>ast` | `<leader>ta` | Toggle AutoSave (`:ASToggle`) | `lua/sethy/core/keymaps.lua` |
| `<leader>f` | `<leader>fm` | Format buffer via LSP | `lua/sethy/core/keymaps.lua` |
| `<leader>s` | `<leader>sr` | Global search & replace word | `lua/sethy/core/keymaps.lua` |
| `<leader>x` | `<leader>cx` | `chmod +x %` | `lua/sethy/core/keymaps.lua` |
| `<leader>l` | `<leader>ll` | Trigger linting for current file | `lua/sethy/plugins/linting.lua` |
| `<leader>ths` | `<leader>tT` | Telescope themes switcher | `lua/sethy/plugins/telescope.lua` |
| `<leader>dB` | `<leader>bd` | Delete buffer (`Snacks.bufdelete()`) | `lua/sethy/plugins/snacks.lua` |
| `<Leader>db` / `dc` | `<Leader>bb` / `bc` | DAP toggle breakpoint / continue | `lua/sethy/plugins/debugging.lua` |

* **Harpoon & AutoSave Fix (`lua/sethy/plugins/auto-save.lua`, `lua/sethy/plugins/harpoon.lua`)**:
  - Updated `auto-save.nvim` `condition` to only save normal modifiable buffers (`&buftype == ""`) and exclude `harpoon` and `oil` filetypes.
  - Updated `harpoon:setup()` to Harpoon v2's `settings = { save_on_toggle = true, sync_on_ui_close = true }`.
  - Added reliable terminal/tmux-safe Harpoon bindings alongside `<C-y>`, `<C-n>`, `<C-s>`:
    - `<leader>1` – `<leader>4` $\rightarrow$ `harpoon:list():select(1..4)` (replacing `<C-i>` which collides with `<Tab>`)
    - `<leader>hp` / `<leader>hn` $\rightarrow$ `harpoon:list():prev()` / `next()` (replacing `<C-S-P>` / `<C-S-N>`)
* **Snacks Tree Explorer & Removed `nvim-tree` (`lua/sethy/plugins/snacks.lua`, `lua/sethy/plugins/oil.lua`)**:
  - Deleted `nvim/.config/nvim/lua/sethy/plugins/nvim-tree.lua`.
  - Added `explorer = { replace_netrw = false }` (preserving `oil.nvim` as default directory explorer) and bound `<leader>-` to `Snacks.explorer()` in `snacks.lua`.
  - Remapped `oil.toggle_float` from `<leader>-` to `<leader>_` in `oil.lua` (`-` still opens Oil in-place).
* **Bottom VS Code-Style Terminal (`lua/sethy/terminalpop.lua`)**:
  - Replaced floating window creation (`relative = "editor"`) with a full-width bottom split (`split = "below"`, `win = -1`, 30% height, `winfixheight = true`, no line numbers/signcolumn) toggled via `<space>/` (`<leader>/`) or `:Terminalpop`, keeping the shell buffer persistent when hidden.

### How to Revert
```bash
git -C ~/dotfiles revert 27aac19
```

---

## 9. 🛡️ Raycast Sleep: Quit LuLu & Lingering `agy` Processes

> **Git status:** Committed and pushed to `origin/macos` in commit `ede4b0d` (`more stuff added, lulu and agy process killing`, which also included `raycast/.local/bin/raycast-wakeup.sh` and `zsh/.zshrc`).

### Problems Solved
1. **LuLu stayed running on sleep:** `/Applications/LuLu.app` (`com.objective-see.lulu.app`) is an `LSUIElement = 1` menu bar app, so the AppleScript `every application process whose background only is false` filter in `raycast-sleep.sh` skipped it.
2. **Lingering `agy` processes consuming RAM:** Opening Antigravity extensions in VS Code or elsewhere left `/Users/milinda/.gemini/bin/agy` processes running. On macOS, full-path invocation truncates `comm`, so `pgrep -x "agy"` missed it.

### Changes Made
* **`raycast/.local/bin/raycast-sleep.sh`** (runs after closing GUI apps and before disabling Bluetooth):
  1. **Quit LuLu:** Checks `pgrep -x "LuLu"`, sends AppleScript `tell application id "com.objective-see.lulu.app" to quit`, waits up to 2s, and falls back to `pkill -TERM -x "LuLu"` / `pkill -KILL -x "LuLu"`. *(Note: `com.objective-see.lulu.extension` is a root-owned macOS Network System Extension managed by `launchd`, so an unprivileged Raycast script cannot kill it and `launchd` respawns active SystemExtensions. `raycast-wakeup.sh` already runs `open -a "Lulu"` on wake.)*
  2. **Stop lingering `agy`, `java`, and LSP processes:** `find_lingering_dev_pids()` scans `ps -u "$USER" -o pid=,ppid=,args=` with `/usr/bin/awk` (skipping macOS system daemons, Raycast, and the script itself) to catch `agy` / `Antigravity.app` / `language_server_*`, `java` / `jdtls`, and native or Node/Python-wrapped LSP servers (`clangd`, `rust-analyzer`, `gopls`, `pyright`, `marksman`, `emmet-ls`, `eslint_d`, `deno lsp`, `ruff server`, Mason LSPs, `*-language-server` / `*-langserver`), sending `TERM`, polling up to 2s, and falling back to `KILL`.

### Verification
- `bash -n ~/dotfiles/raycast/.local/bin/raycast-sleep.sh` passed (exit `0`).
- Read-only `find_lingering_dev_pids` dry-run verified matched processes cleanly with zero false positives (full sleep script not executed live during verification).

### How to Revert
```bash
git -C ~/dotfiles checkout ede4b0d~1 -- raycast/.local/bin/raycast-sleep.sh
```

---

## 10. ☕ Doom Emacs: Java LSP (`lsp-java` + JDT.LS) & Clipboard Isolation

### Problems Solved
1. **Java LSP not starting in Doom Emacs:** `:lang (java +lsp)` was enabled in `doom/.config/doom/init.el`, but `:tools lsp` was commented out, so `lsp-mode` and `lsp-java` were never installed or loaded. Additionally, `jdtls` 1.57+ requires Java 21+ to launch the server while `/usr/bin/java` resolved to Zulu 17, and upstream `lsp-java-9-args` passed `"--add-opens java.base/..."` as a single space-separated argv token rejected by OpenJDK 21.
2. **Vim-style copy/cut overwriting macOS system clipboard:** Evil's `y`, `d`, `c`, `x`, `s`, `p` synced with the macOS clipboard via `select-enable-clipboard = t`.
3. **Java LSP importing giant mono-repo (`Programs`) & Corfu traceback:** Opening a standalone `.java` file inside `~/ghq/github.com/legion2004/Programs` climbed to `Programs/.git`, prompting to watch 1,100 directories and triggering Android Gradle downloads (`kotlin-gradle-plugin-api`) from unrelated subprojects, which also caused `corfu--debug` errors on `lsp-completion-at-point` during the multi-minute import.

### Changes Made
* **`doom/.config/doom/init.el`**:
  - Enabled `:tools lsp` (alongside `:tools pdf`, `:lang (java +lsp)`, and `:lang latex`) and ran `~/.config/emacs/bin/doom sync`.
* **Eclipse JDT.LS `1.57.0` Installation**:
  - Installed `jdt-language-server-1.57.0-202602261110.tar.gz` into `~/.config/emacs/.local/etc/lsp/eclipse.jdt.ls/`.
* **`doom/.config/doom/config.el`**:
  - Set `(setq select-enable-clipboard nil)` so Evil copy/cut stays inside Emacs's `kill-ring` (`"+y` / `"+p` and `s-c` / `s-v` / `s-x` still access the system clipboard).
  - Scoped Java LSP roots cleanly (`lsp-auto-guess-root t`, `lsp-enable-file-watchers nil`, and `+java-lsp-scope-root-a` advice on `lsp--suggest-project-root`): uses Maven/Gradle/Eclipse root markers (`pom.xml`, `build.gradle`, `settings.gradle`, `gradlew`, `.project`) when present, and falls back to `default-directory` for standalone Java files instead of climbing up to a mono-repo `.git` root.
  - Advised `cape-wrap-silent` around `lsp-completion-at-point` so transient LSP startup/cancellation errors do not trigger `corfu--debug` backtraces.
  - Configured `lsp-java`:
    - `lsp-java-java-path` $\rightarrow$ `/opt/homebrew/opt/openjdk@21/bin/java`
    - Fixed `lsp-java-9-args` (`"--add-opens=..."` syntax)
    - Set `lsp-java-server-config-dir` to `config_mac_arm` on Apple Silicon
    - Registered `JavaSE-17` (`/Library/Java/JavaVirtualMachines/zulu-17.jdk/Contents/Home`, default) and `JavaSE-21` (`/opt/homebrew/opt/openjdk@21/libexec/openjdk.jdk/Contents/Home`) in `lsp-java-configuration-runtimes`.

### How to Revert
1. Remove the clipboard and `lsp-java` blocks from `doom/.config/doom/config.el`.
2. Comment out `lsp` in `doom/.config/doom/init.el` and run `~/.config/emacs/bin/doom sync`.
3. Optionally remove the server cache: `rm -rf ~/.config/emacs/.local/etc/lsp/eclipse.jdt.ls`.

---

## 11. 🎨 Doom Emacs: Tree-sitter Highlighting & Zero-Padding `vterm`

### Changes Made
* **`doom/.config/doom/init.el`**:
  - Enabled `:term vterm` for in-editor terminal emulation (`SPC o t` / `SPC o T`).
  - Enabled `:tools tree-sitter` (which automatically sets `treesit-font-lock-level` to `4`) and added `+tree-sitter` for `java`, `python`, `javascript`, `cc`, `rust`, and `go` (switching `java` from `+lsp` to `+tree-sitter`).
* **`doom/.config/doom/config.el`**:
  - Removed left/right popup margins (`(setq +popup-margin-width nil)`), set `(setq window-resize-pixelwise nil)`, zeroed `internal-border-width` (`default-frame-alist` and live frames), and guarded recursive resizes with `+vterm--adjusting-p`.
  - Added `+vterm-zero-padding-h` (calling `+vterm--apply-zero-padding`) on `+popup-create-window-hook` (depth `90`, overriding `+popup-adjust-fringes-h`), `vterm-mode-hook` (depth `90`), and `window-size-change-functions` (depth `-10`): sets 1px left/right fringes (`window-max-chars-per-line` requires both non-zero with `overflow-newline-into-fringe` to avoid losing a right-hand text column), zero margins, and trims remainder pixels below `(frame-char-height)` from bottom `vterm` windows.
  - Changed default `vterm` popup (`SPC o t` / `*doom:vterm-popup*`) to a persistent 40% right sidebar (`:side 'right :size 0.4`) like VS Code's right panel, and added `+vterm/toggle-bottom` on `SPC o h` (35% horizontal bottom split, moving from right to bottom seamlessly without creating a prefix conflict with `SPC o t`).

### How to Revert
1. Remove the zero-padding / `vterm` settings from `doom/.config/doom/config.el`.
2. Revert module flags in `doom/.config/doom/init.el` and run `~/.config/emacs/bin/doom sync`.

---

## 12. 🐟 Fish: Guard Tide `kubectl` Prompt Item & Add OrbStack `PATH`

### Problem
Running commands in Fish (e.g., `javac` / `java` when Tide refreshes the prompt) printed `fish: Unknown command: kubectl` from `~/.config/fish/functions/_tide_item_kubectl.fish` line 2. OrbStack created `~/.kube` and installed `kubectl` in `~/.orbstack/bin`, which wasn't in Fish's `PATH` for existing sessions, and `_tide_item_kubectl` invoked `kubectl` without checking `command -q kubectl`.

### Changes Made
* **`fish/.config/fish/functions/_tide_item_kubectl.fish`** (synced to `~/.config/fish/functions/_tide_item_kubectl.fish`):
  - Added `command -q kubectl; or return` before running `kubectl config view ...`.
* **`fish/.config/fish/config.fish`**:
  - Added `"$HOME/.orbstack/bin"` to the `PATH` setup loop.

### Verification
- `fish -n` passed on both modified Fish files.
- Verified `_tide_item_kubectl` under a minimal `PATH=/usr/bin:/bin` (without `kubectl`) returns cleanly with exit `0` and no stderr.

### How to Revert
1. Remove `command -q kubectl; or return` from `_tide_item_kubectl.fish`.
2. Remove `"$HOME/.orbstack/bin"` from `fish/.config/fish/config.fish`.
