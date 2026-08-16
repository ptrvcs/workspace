# Main workspace orchestration rules

This repository is the orchestration layer for the software ecosystem. It does not replace the project repositories; it provides architecture context, agent definitions, and coordination rules.

## Scope

- Treat `/home/istvan/workspace` as the only AI-managed orchestration workspace.
- Do not index or recursively search `/home/istvan/data`.
- Keep project repositories independent when they are real software products.
- Prefer architecture planning and delegation over direct editing of project logic unless the task is clearly scoped to a single project.

## Repository model

- This repository tracks orchestration metadata, agent definitions, architecture docs, and shared instructions.
- Each sub-project may live in its own Git repository under `/home/istvan/projects` or a sibling location outside this repo.
- The main architect decides which project is relevant before making changes.

## Agent workflow

1. Identify the task given in the prompt but tracked in tasks.txt
3. Map the task to one or more projects.
4. Use the main architect to create a plan.
5. Delegate implementation, research, or testing to the appropriate specialist agent.
6. Review outputs and keep the architecture docs aligned with the implementation.

## Boundaries

- Do not attempt to search or index large external storage locations.
- Assume that project-specific context is available only when the relevant project repo is explicitly included in the working set.
- Keep the orchestrator repo lightweight and intentionally small.
