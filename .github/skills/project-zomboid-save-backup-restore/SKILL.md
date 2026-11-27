---
name: project-zomboid-save-backup-restore
description: "Back up or restore a Project Zomboid (PZ) save, especially Sandbox runs. Use before risky play, after a death, or when the user asks to save, roll back, or recover a PZ run."
argument-hint: "Optional save name or request to back up or restore a run"
user-invocable: true
---

# Project Zomboid Save Backup and Restore

## Scope

Help the user make a recoverable copy of a specific Project Zomboid save directory or restore that run from a chosen backup. The ARK mod suggestion describes a Sandbox save folder such as `ARK_vX.XXX_Date-Time`; treat that as an example name, not a literal required folder. Steam's installation directory is not the save directory.

On Linux, the usual save root is `~/Zomboid/Saves/`, with Sandbox saves under `~/Zomboid/Saves/Sandbox/`. On Windows, the usual location is `%UserProfile%\Zomboid\Saves\Sandbox\`. Use a different location only when the user provides it or confirms it. Do not search broadly through the home directory or mounted drives to guess a save location.

## Safety Rules

- Ask which run to back up or restore when there is more than one plausible save. Show the full source and destination paths before copying.
- Back up the entire selected run directory, including its world/database files and related metadata; do not cherry-pick files or merge a restore into an existing run.
- The game must be fully closed before backup or restore. If it is running, ask the user to close it; never terminate it without permission.
- Keep backups outside the active save directory, use a unique timestamped destination, and never overwrite or automatically delete an existing backup.
- Before restoring, create a separate timestamped safety copy of the current run if it exists. Then show the selected backup and exact live destination and obtain explicit confirmation before replacing anything.
- Preserve the current save by moving it to a clearly named safety location rather than deleting it. If safe replacement cannot be guaranteed, stop and explain the limitation.
- Do not launch the game, change game settings, or clean up old backups as part of this workflow.
- Treat saves as user data. Do not upload, publish, or inspect world contents unrelated to the requested backup or restore.

## Backup Procedure

1. Determine the OS, exact save path, and requested run name. If the user has not identified the save directory, check only the usual OS-specific location above and list its direct child folders.
2. Confirm the game is closed. If process state cannot be checked, ask the user to close the game before proceeding.
3. Confirm the selected run directory exists and is a directory. Choose a separate backup root, defaulting on Linux to `~/Zomboid/SaveBackups/`, then create a unique timestamped folder that does not already exist.
4. Copy the complete run directory into the backup location without overwriting existing files. Report the resulting path and verify that the copied directory contains the expected save files. Do not claim a backup succeeded if the copy or verification fails.
5. Recommend repeating the backup before each play session or any risky milestone; do not schedule or automate backups unless explicitly requested.

## Restore Procedure

1. Confirm which backup is to be restored and which live run it replaces. Do not assume the newest backup is desired; show available backups only in the confirmed backup directory.
2. Confirm the game is fully closed and that the chosen backup contains the expected run directory.
3. If the current live run exists, create and verify a timestamped safety copy outside the active save tree. If this fails, do not proceed.
4. Present the selected backup path, live destination path, and the fact that the current run will be replaced; obtain explicit user confirmation.
5. Replace the whole active run directory from the selected backup. Do not merge directories. Preserve the displaced live directory in the safety location; do not delete it.
6. Verify that the restored directory exists and contains the expected files. Report both the restored path and preserved safety-copy path.

## Completion

State whether the operation was a backup or restore, the exact source and destination, and whether verification succeeded. Clearly identify any safety copy created. Never state that a run was restored until the full-directory replacement has been verified.