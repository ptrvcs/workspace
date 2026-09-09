# Project registry

This file defines the known software ecosystem for the orchestrator repository.

## Orchestration workspace

- Repository: `/home/istvan/workspace`
- Role: architecture, coordination, shared instructions, and agent definitions
- Scope: workspace-wide planning and delegation

## External project repositories

Project repositories should live outside this repo, typically under `/home/istvan/projects`, but they remain independent Git repositories.

### Example entries

#### midi-controller
- Status: planned
- Repository: `/home/istvan/projects/midi-controller`
- Purpose: MIDI hardware/control application
- Notes: Project-level AGENTS.md and Docker environment should live in that repository.

#### homecolor
- Status: planned
- Repository: `/home/istvan/projects/homecolor`
- Purpose: visual / lighting control project
- Notes: Keep project specifics isolated from the orchestration repo.

#### music_player
- Status: planned
- Repository: `/home/istvan/projects/music_player`
- Purpose: music-player product
- Notes: Keep implementation and framework choices in this project; select its stack during project initialization.

## Rule

The orchestrator repo tracks ecosystem context. It does not replace a project's own repository history, source tree, or CI configuration.
