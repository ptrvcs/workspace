# Architecture instructions

This repository is the orchestration layer for the software ecosystem.

## Required behavior

- Keep the workspace bounded to `/home/istvan/workspace`.
- Never treat `/home/istvan/data` as project context.
- Prefer architecture-level planning over broad filesystem scans.
- Use project-local repos when a task is clearly scoped to one product.
- Do not create or update `ai_log.txt`; communicate task progress in the active session.
- Create or update durable progress logs only when the user explicitly requests them or the task requires a maintained record.

## Decision rule

If a request could affect multiple projects, analyze it at the orchestration level first. If it is local to one project, route it to that project repo and project-specific AGENTS.md.
