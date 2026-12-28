# System Changes Log

Permanent, append-only chronological log of system, service, package, configuration, troubleshooting, and repository changes for this machine and dotfiles setup.

> **Rules for maintainers & AI agents:** See [AGENTS.md](./AGENTS.md). Append new entries at the bottom of the relevant timeline section in chronological order (start → end). Never delete prior entries or log secrets (passwords, tokens, private keys, or personal emails).

---

## Machine & Repo Snapshot (as of `2026-12-28T20:24:17+05:30`)

| Item | Value |
| --- | --- |
| Computer name | `MILI` |
| OS | Windows 11 Home Single Language (`26H2`, build `26300.10253`, reported `ProductName`: Windows 10 Home Single Language) |
| OS Install Date | `2025-04-15T14:48:51+05:30` |
| User account | `MILI\milin` (SID suffix `-1001`, `PrincipalSource: MicrosoftAccount`, member of `Administrators`) |
| `PasswordLastSet` | `2025-04-15T16:26:15+05:30` |
| `DevicePasswordLessBuildVersion` | `2` (Windows Hello-only sign-in for Microsoft accounts is ON) |
| `LastLoggedOnProvider` | `{D6886603-9D2F-4EB2-B667-1971041FA96B}` (`NGC Credential Provider`) |
| `LastLoggedOnSAMUser` | `.\milin` |
| Dotfiles repo | `C:\Users\milin\ghq\github.com\legion2004\dotfiles` (branch: `windows`) |
| OpenSSH server | Scoop `openssh` `10.0.0.0p2` (`OpenSSH_for_Windows_10.0p2 Win32-OpenSSH-GitHub, LibreSSL 4.2.0`) |
| `sshd` service path | `"C:\Users\milin\scoop\apps\openssh\10.0.0.0p2\sshd.exe"` (`Automatic`, `LocalSystem`) |
| `sshd.exe` IFEO `MitigationOptions` | `00-00-00-00-00-00-00-00-00-00-00-00-00-00-00-00-00-00-10` (Redirection Guard enabled) |
| Tailscale | `1.106.6` (`RunSSH: false`, `ShieldsUp: false`) |
| Tailscale IPv4 | `100.80.13.63` (previously `100.107.60.30` before Tailscale reinstall on `2026-12-28`) |
| Herdr (`herdr-core` / `hc`) | `0.1.23` (Scoop + copied to `C:\Users\milin\AppData\Local\Programs\herdr-core\`) |
| Herdr App (`herdr-app`) | `0.1.13` (Scoop) |
| Mac client | OpenSSH `9.9p2`, `hc 0.1.23` |
| WSL | `kiri` (Running, WSL 2) |

---

## Pre-Incident Updates & Recent Context

### Windows Updates (prior to `2026-12-28` SSH incident)
- **`2026-12-22`** — Installed `KB5135565` (Security Update).
- **`2026-12-24`** — Installed `KB5137299` (Update) and `KB5143899` (Update); `C:\Windows\System32\OpenSSH` directory timestamp updated at `2026-12-24T10:11:04+05:30`.
- **`2026-12-24`** — Scoop `herdr-core` `0.1.23` (`16:33:42+05:30`) and `herdr-app` `0.1.13` (`17:27:49+05:30`) installed/updated.

### Git Commits (branch `windows`, recent history before this log)

| Commit | Date / Time (ISO-8601) | Branch | Message |
| --- | --- | --- | --- |
| `83376e0` | `2026-12-13T16:00:41+05:30` | `windows` | `raycast: add script to export today's clipboard images` |
| `2a7c303` | `2026-12-13T16:09:45+05:30` | `windows` | `homebrew: add stowable Brewfile` |
| `07e7107` | `2026-12-13T17:08:31+05:30` | `windows` | `raycast(sleep): quit Handy dictation app and worker process` |
| `2549cfa` | `2026-12-15T08:04:48+05:30` | `windows` | `nvim(keymaps): bind <leader>bk to bufdelete and <leader>tk to Telescope keymaps` |
| `b238846` | `2026-12-24T16:46:37+05:30` | `windows` | `herdr: add stowable Herdr and Herdr App configurations` |
| `fff6249` | `2026-12-24T16:48:48+05:30` | `windows` | `raycast(wakeup): launch Floorp on wake` |
| `53127ad` | `2026-12-24T17:02:27+05:30` | `windows` | `feat(windows): add Herdr configuration branch` |
| `6c7c089` | `2026-12-24T17:11:55+05:30` | `windows` | `chore(windows): remove unsupported apps and scripts` |
| `441ab1b` | `2026-12-24T17:14:42+05:30` | `windows` | `fix(windows): match Herdr prefix to tmux Ctrl+T` |
| `76c6176` | `2026-12-24T17:18:51+05:30` | `windows` | `fix(windows): add Ctrl+T Herdr prefix fallback` |

---

## Chronological Changes & Diagnostics Log

### `2026-12-28` — Windows OpenSSH, Tailscale, and Herdr (`hc`) Remote Connection Fix

#### `2026-12-28T16:15:09+05:30` — Initial `sshd` service failure (prior to this agent session)
- **Actor:** System / prior diagnostics
- **Type:** Incident
- **Details:**
  - `sshd` service was configured with Scoop junction path `C:\Users\milin\scoop\apps\openssh\current\sshd.exe` (junction target: `C:\Users\milin\scoop\apps\openssh\10.0.0.0p2`).
  - SCM logged events `7040` (start type changed demand → auto), `7009` (30000 ms timeout), and `7000` (failed to respond in timely fashion).
  - Running `sshd.exe -t -f sshd_config_default` via the `current` junction exited with `0xC00004BC` ("The path cannot be traversed because it contains an untrusted mount point"). Running from the real versioned directory returned exit `0`.
  - Root cause confirmed later in this session: Windows IFEO `MitigationOptions` (`00-00-00-00-00-00-00-00-00-00-00-00-00-00-00-00-00-00-10`, Redirection Guard) on `sshd.exe` blocks traversal of user-created junctions.
  - `C:\ProgramData\ssh\sshd_config` and host keys did not exist at the start of diagnostics; no listener was present on TCP port 22. Firewall rule `OpenSSH Server (sshd)` (TCP 22 inbound Allow) was already enabled.

#### `2026-12-28T16:27:37+05:30` to `2026-12-28T16:48:07+05:30` — OpenSSH service & host key restoration (user repair attempt, prior to this agent session)
- **Actor:** User (elevated PowerShell)
- **Type:** System change
- **Details:**
  - `sc.exe delete sshd` succeeded (`[SC] DeleteService SUCCESS`).
  - `Add-WindowsCapability -Online -Name OpenSSH.Server~~~~0.0.1.0` failed with `Class not registered`; `C:\Windows\System32\OpenSSH\sshd.exe` does not exist (client tools only).
  - `ssh-keygen -A` generated server host keys (`ssh_host_rsa_key`, `ssh_host_ecdsa_key`, `ssh_host_ed25519_key` and `.pub`) under `C:\ProgramData\ssh\` (`16:27:37`–`16:27:38+05:30`).
  - Copied `C:\Users\milin\scoop\apps\openssh\10.0.0.0p2\sshd_config_default` → `C:\ProgramData\ssh\sshd_config` (`16:48:02+05:30`, 2230 bytes).
  - Ran `C:\Users\milin\scoop\apps\openssh\10.0.0.0p2\install-sshd.ps1` (`16:48:07+05:30`), registering `sshd` and `ssh-agent` services directly against the real versioned folder `C:\Users\milin\scoop\apps\openssh\10.0.0.0p2\` (SCM event `7045`), and set `sshd` startup type to `Automatic` (SCM event `7040`).
  - Created `C:\ProgramData\ssh\logs` (`16:48:07+05:30`) and updated `openssh-events.man` (`16:48:03+05:30`).

#### `2026-12-28T17:37:23+05:30` — Tailscale service reinstalled (prior to this agent session)
- **Actor:** User / installer
- **Type:** System change
- **Details:**
  - SCM event `7045` recorded installation of `Tailscale` service (`"C:\Program Files\Tailscale\tailscaled.exe"`, `auto start`, `LocalSystem`).
  - PSReadLine history showed an earlier `winget uninstall --id Tailscale.Tailscale`.
  - Windows Tailscale IPv4 changed from `100.107.60.30` to `100.80.13.63`.

#### `2026-12-28T17:53:20+05:30` — `sshd` terminated during profile service stop
- **Actor:** System
- **Type:** Event
- **Details:**
  - SCM event `7034`: `OpenSSH SSH Server` terminated unexpectedly (1st time), coinciding with `Microsoft-Windows-User Profiles Service` event `1532` (stopped). Service restarted at `19:22:49+05:30` (PID `4536`, listening on `0.0.0.0:22` and `:::22`).

#### `2026-12-28T19:23:32+05:30` — Console PIN typo (unrelated to SSH)
- **Actor:** User (local console)
- **Type:** Security event
- **Details:**
  - Security Event `4625`: `Logon Type: 2`, `Logon Process: User32`, `Status: 0xC000006D`, `Sub Status: 0xC0000380` (`STATUS_SMARTCARD_WRONG_PIN`).

#### `2026-12-28T19:49:59+05:30` to `2026-12-28T19:59:00+05:30` — Read-only SSH, Windows auth, and update diagnostics
- **Actor:** Antigravity (non-elevated session, `IS_ADMIN: False`)
- **Type:** Diagnostic (read-only — no files, services, or registry keys modified)
- **Findings:**
  - `sshd` Running (`Automatic`, `LocalSystem`), valid Microsoft Authenticode signature on `C:\Users\milin\scoop\apps\openssh\10.0.0.0p2\sshd.exe`, listening on `0.0.0.0:22` and `:::22`.
  - `C:\ProgramData\ssh\sshd_config` is byte-for-byte identical to `sshd_config_default` (default `PasswordAuthentication yes`, `PubkeyAuthentication yes`, `Match Group administrators` → `__PROGRAMDATA__/ssh/administrators_authorized_keys`).
  - Neither `C:\ProgramData\ssh\administrators_authorized_keys` nor `C:\Users\milin\.ssh\authorized_keys` existed at this time.
  - `OpenSSH/Operational` and `OpenSSH/Admin` both enabled with `RecordCount: 0`; `wevtutil gp OpenSSH` and `C:\ProgramData\ssh\logs` returned Access Denied in non-elevated shell.
  - `DevicePasswordLessBuildVersion = 2`, `LastLoggedOnProvider = NGC Credential Provider`, `LastLoggedOnSAMUser = .\milin`, `PasswordLastSet = 2025-04-15T16:26:15+05:30` (622.1 days old).
  - `UserFlags: 66049` (`UF_SCRIPT | UF_NORMAL_ACCOUNT | UF_DONT_EXPIRE_PASSWD`).
  - `net accounts`: lockout threshold `10`, duration `10` min, observation window `10` min.
  - `tailscale debug prefs`: `RunSSH: false`, `ShieldsUp: false`, `CorpDNS: true`. Tailscale version `1.106.6`.
  - Confirmed Tailscale SSH server is not supported on Windows; Tailscale only tunnels TCP 22 to Windows OpenSSH.
  - Confirmed IFEO registry key `HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\sshd.exe` has `MitigationOptions = 00-00-00-00-00-00-00-00-00-00-00-00-00-00-00-00-00-00-10` (Redirection Guard), directly explaining the `0xC00004BC` junction failure on Scoop's `current\sshd.exe`. (`MitigationOptions` was intentionally **not** modified.)
  - Confirmed Windows Update history (`KB5135565`, `KB5137299`, `KB5143899`) and `C:\Windows\System32\OpenSSH` modified `2026-12-24T10:11:04+05:30`.
  - Checked WSL (`kiri` running, no `bash` in `/bin/sh`) and confirmed no `herdr`/`ssh` portproxy rules (`netsh interface portproxy show all` empty).

#### `2026-12-28T19:59:58+05:30` to `2026-12-28T20:03:11+05:30` — Elevated SSH diagnostics & failed password log analysis
- **Actor:** User (elevated PowerShell 7.7.1) + Antigravity analysis
- **Type:** Diagnostic (read-only)
- **Commands & Results:**
  - `icacls C:\ProgramData\ssh\ssh_host_*_key` → exact ACLs (`NT AUTHORITY\SYSTEM:(F)`, `BUILTIN\Administrators:(F)` only on all 3 private host keys).
  - `& 'C:\Users\milin\scoop\apps\openssh\10.0.0.0p2\sshd.exe' -t -f C:\ProgramData\ssh\sshd_config` → exit `0`, no output.
  - `C:\ProgramData\ssh\logs` → empty (`sshd.log` absent).
  - Security Event `4625` results:
    - `19:59:58`, `20:00:08`, `20:00:17+05:30` — `Logon Type: 8`, `Logon Process: Advapi`, `Account Name: -`, `Account Domain: -`, `Status: 0xC000006D`, `Sub Status: 0xC000006A` (`STATUS_WRONG_PASSWORD`). Confirmed Windows matched the account but rejected the password against the local verifier (stale from `2025-04-15` / Windows Hello-only / PIN-vs-password mismatch).
    - `20:01:29`, `20:01:31+05:30` — `Logon Type: 8`, `Logon Process: Advapi`, `Account Name: NOUSER`, `Account Domain: mili`, `Status: 0xC000006D`, `Sub Status: 0xC0000064` (`STATUS_NO_SUCH_USER`). Unresolvable username sent to OpenSSH 10.0 (mapped to `NOUSER`).

#### Between `2026-12-28T20:03:11+05:30` and `2026-12-28T20:16:06+05:30` — SSH administrator public key added
- **Actor:** User (elevated PowerShell)
- **Type:** System change
- **Details:**
  - Created `C:\ProgramData\ssh\administrators_authorized_keys` (verified present at `2026-12-28T20:24:17+05:30`; contents intentionally not logged).
  - `C:\Users\milin\.ssh\authorized_keys` remains absent (not used for Administrator accounts under current `sshd_config`).
  - Result: SSH over Tailscale to `milin@100.80.13.63` succeeded from Mac (`hc machine add` connected and detected `Windows_NT-x86_64`).

#### `2026-12-28T20:16:06+05:30` to `2026-12-28T20:18:10+05:30` — Fixed `hc machine add` failing to detect `herdr-core` on Windows
- **Actor:** Antigravity (non-elevated session)
- **Type:** System change (file copy — no registry, service, Scoop, or `PATH` changes)
- **Problem / Error:**
  - On Mac: `hc machine add milin@100.80.13.63` reported:
    - `milin@100.80.13.63 has no hc. Copy this hc (0.1.23) there? [Y/n]`
    - `error: hc 0.1.23 has no build for Windows_NT-x86_64`
    - `hint: install hc there yourself`
- **Root Cause:**
  - `herdr-core` `0.1.23` was already installed via Scoop (`C:\Users\milin\scoop\apps\herdr-core\0.1.23\herdr-core.exe`, shim `C:\Users\milin\scoop\shims\hc.exe` → `current\herdr-core.exe`) and running (`PIDs 5588, 9056, 14164, 14396`).
  - Inspection of `herdr-core.exe` binary strings confirmed `hc machine add` hardcodes checking `.\AppData\Local\Programs\herdr-core\herdr-core.exe` via `cmd /d /c "if exist ..."` over SSH (ignoring Scoop).
  - When missing, `hc` attempts to download `Windows_NT-x86_64` instead of the release target name `windows-x86_64`.
- **Change Applied (`2026-12-28T20:17:30+05:30`):**
  - Created directory `C:\Users\milin\AppData\Local\Programs\herdr-core` (previously absent).
  - Copied **real files** (deliberately **not** a junction or symlink to Scoop's `current`, to avoid Redirection Guard `0xC00004BC` over SSH) from `C:\Users\milin\scoop\apps\herdr-core\0.1.23\`:
    - `herdr-core.exe` (`9,798,944` bytes)
    - `conpty\conpty.dll` (`109,920` bytes)
    - `conpty\x64\OpenConsole.exe` (`1,066,296` bytes)
    - `LICENSE` (`11,558` bytes)
    - `THIRD-PARTY-NOTICES\herdr-core.txt`
    - `THIRD-PARTY-NOTICES\Microsoft.Windows.Console.ConPTY-LICENSE.txt` (`1,116` bytes)
    - `THIRD-PARTY-NOTICES\Microsoft.Windows.Console.ConPTY-NOTICE.md` (`23,176` bytes)
  - Exact command:
    ```powershell
    $src = 'C:\Users\milin\scoop\apps\herdr-core\0.1.23'
    $dst = 'C:\Users\milin\AppData\Local\Programs\herdr-core'
    New-Item -ItemType Directory -Force -Path $dst | Out-Null
    Copy-Item -Recurse -Force "$src\herdr-core.exe", "$src\conpty", "$src\LICENSE", "$src\THIRD-PARTY-NOTICES" -Destination $dst
    ```
- **Verification:**
  - `C:\Users\milin\AppData\Local\Programs\herdr-core\herdr-core.exe --version` → `hc 0.1.23`.
  - From `C:\Users\milin`: `cmd /d /c "if exist .\AppData\Local\Programs\herdr-core\herdr-core.exe (.\AppData\Local\Programs\herdr-core\herdr-core.exe --version) else (echo MISSING & exit /b 127)"` → `hc 0.1.23`.
  - `C:\Users\milin\AppData\Local\Programs\herdr-core\herdr-core.exe ls` → exit `0`, connected cleanly to the running `herdr-core` server (returned live terminals `t1`, `t8`, `t12`).
- **Rollback:**
  ```powershell
  Remove-Item -Recurse -Force 'C:\Users\milin\AppData\Local\Programs\herdr-core'
  ```

#### `2026-12-28T20:24:17+05:30` — Created `system_changes.md` and `AGENTS.md`
- **Actor:** Antigravity
- **Type:** Repository change
- **Paths created:**
  - `C:\Users\milin\ghq\github.com\legion2004\dotfiles\system_changes.md`
  - `C:\Users\milin\ghq\github.com\legion2004\dotfiles\AGENTS.md`
- **Git commit:** Committed on branch `windows` as `docs(windows): add system_changes.md log and AGENTS.md instructions` (self-referential hash omitted; see `git log -1` and record future commit hashes here).

---

## Open Notes & Follow-ups

1. **Test from Mac:** Run `hc machine add milin@100.80.13.63` (note new Tailscale IP `100.80.13.63`, not `100.107.60.30`).
2. **Keeping `herdr-core` updated:** Because `C:\Users\milin\AppData\Local\Programs\herdr-core\` is a standalone copy of Scoop's `0.1.23`, upgrading `herdr-core` via Scoop later will not auto-update that copy. Re-copy the new version or run `irm https://releases.herdr.dev/core/install.ps1 | iex` when updating.
3. **Password SSH (optional):** Password login remains rejected with `0xC000006A` until Windows Hello-only (`DevicePasswordLessBuildVersion = 2`) is turned off and the password verifier is refreshed via a password unlock at the lock screen. Public-key auth (`administrators_authorized_keys`) is already in place.
4. **Redirection Guard on `sshd.exe`:** `MitigationOptions` was intentionally left enabled. If Scoop-installed tools run inside SSH sessions ever fail with `0xC00004BC` ("untrusted mount point"), address that specifically (preferring non-junction paths over disabling security mitigations).
5. **GNU Stow:** If Stow is used on this repo, consider adding `system_changes.md` and `AGENTS.md` to `.stow-local-ignore` so they are not symlinked into `$HOME`.

---

## Entry Template (copy for future entries)

```markdown
#### `YYYY-MM-DDTHH:MM:SS+05:30` — Short title of change
- **Actor:** Antigravity | User | System
- **Type:** System change | Repository change | Git commit | Package change | Diagnostic | Rollback
- **Scope / Paths:** Exact file paths, registry keys, services, or packages
- **Reason:** Why this change was made (root cause or goal)
- **Commands / Changes:** Exact commands run or edits applied (no secrets)
- **Git commit:** `<hash>` (`<branch>`) — `<message>` (or `None / uncommitted`)
- **Verification:** Command run and observed result
- **Rollback:** How to undo this change safely
```
