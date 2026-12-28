# Agent Instructions (`AGENTS.md`)

Instructions for all AI coding/system agents operating in this repository (`C:\Users\milin\ghq\github.com\legion2004\dotfiles`) or making related host-system changes on this machine.

## Mandatory Change Logging (`system_changes.md`)

1. **Read first:** Before making system, service, package, SSH/network, or dotfiles changes, read [system_changes.md](./system_changes.md) so you have full context on prior changes, workarounds, and known machine quirks.
2. **Document every change:** Every change you apply — whether inside this repository **or** on the host OS (files, configs, Scoop/winget packages, services, scheduled tasks, registry keys, firewall rules, environment variables, etc.) — MUST be appended to [system_changes.md](./system_changes.md).
3. **Chronological & append-only:**
   - Keep entries in chronological order (start → end) so the file tracks the complete history from beginning to end.
   - Never delete, overwrite, or rewrite previous entries. If a previous change is reversed, corrected, or superseded, append a **new** entry describing the correction or rollback.
4. **Always record proper date and time:**
   - Check the system clock instead of guessing.
   - Use full ISO-8601 timestamps with the local timezone offset (e.g., `2026-12-28T20:24:17+05:30`).
5. **Include complete, verifiable details in every entry** (use the template at the bottom of `system_changes.md`):
   - **Actor** (which agent, user, or system process made the change)
   - **Type** (`System change`, `Repository change`, `Git commit`, `Package change`, `Diagnostic`, `Rollback`)
   - **Scope / Paths** (exact file paths, registry keys, services, packages, and versions)
   - **Reason** (goal or confirmed root cause — separate facts from hypotheses)
   - **Commands / Changes** (exact commands run or edits made)
   - **Git commit** (if any commit was created, record hash, branch, ISO-8601 commit timestamp, and message; update the Git Commits table too; if none was made, explicitly write `None / uncommitted`)
   - **Verification** (command(s) run and exact observed result/exit code)
   - **Rollback** (how to cleanly undo the change)
6. **Commit logging:** Whenever a `git commit` is made in this repo (or referenced as part of a task), record its short hash, ISO-8601 timestamp with timezone, branch, and commit message in `system_changes.md`. Never commit changes unless the user asked for a commit or confirmed it.
7. **Distinguish actions accurately:** Clearly separate *read-only diagnostics*, *changes actually applied*, *user-performed actions*, and *unverified recommendations*. Do not claim a recommended step was completed unless verified.

## Security & Safety Rules

- **Never log secrets:** Do not write passwords, API keys, tokens, private SSH keys (`id_ed25519`, etc.), `authorized_keys` contents, or unnecessary personal email addresses into `system_changes.md` or any repo file.
- **Check elevation & blast radius:** Verify whether the session is elevated before attempting admin operations. Never try to bypass UAC, access controls, or Windows security mitigations silently.
- **Preserve existing state:** Before overwriting user config files (such as `authorized_keys` or `sshd_config`), check whether they already exist and preserve existing entries.
- **Windows Redirection Guard caveat:** `sshd.exe` has Redirection Guard (`MitigationOptions`) enabled on this machine, so user-created NTFS junctions/symlinks (such as Scoop's `current` junctions) can fail with `0xC00004BC` when traversed by `sshd` or over SSH. Prefer direct versioned paths or real file copies where required, and document the update caveat in `system_changes.md`.
- **Update snapshot when it drifts:** If a change alters items in the `Machine & Repo Snapshot` table in `system_changes.md` (e.g., IP address, package version, service path, OS build), update the snapshot date/value AND still append a dated entry in the chronological log.
