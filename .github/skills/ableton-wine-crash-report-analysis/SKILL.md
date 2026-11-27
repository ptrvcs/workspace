---
name: ableton-wine-crash-report-analysis
description: "Analyze Ableton Live crash reports, Live Reports folders, or Ableton Wine/Lutris wrapper logs. Use when Ableton crashes under Wine and the user wants evidence-based analysis of either log source."
argument-hint: "Optional report filename or a request to analyze the newest reports"
user-invocable: true
---

# Ableton Wine Crash Report Analysis

## Scope

Analyze only crash reports in the dedicated Ableton Wine Staging prefix and wrapper logs in the explicitly permitted directory:

```text
~/.local/share/lutris/prefixes/ableton-live11/drive_c/users/istvan/AppData/Roaming/Ableton/Live Reports
```

This is the host-side mapping of `C:\users\istvan\AppData\Roaming\Ableton\Live Reports`.

Wrapper logs are limited to direct files matching:

```text
/home/istvan/ableton-logs/ableton_log_*.txt
```

Use a different prefix or report directory only when the user explicitly supplies it. Use a different wrapper-log path only when the user explicitly names it. Do not search recursively through `$HOME`, other Wine prefixes, mounted storage, or `/home/istvan/data` to discover reports or wrapper logs.

## Safety Rules

- Treat reports as potentially private diagnostic data; quote only the lines needed to support a finding.
- Read direct files in the two permitted locations only. Do not inspect sibling directories or follow paths embedded in a report or log.
- Inspect at most the ten newest Live Reports files unless the user names a specific file. For wrapper logs, inspect only the newest matching file, or a specific matching file named by the user.
- Do not modify, delete, archive, upload, or move reports.
- Do not change Wine, PipeWire, WineASIO, registry settings, or launch Ableton while analyzing a report.
- Clearly separate report facts from hypotheses. Do not claim a root cause without supporting evidence.

## Procedure

1. Resolve the Live Reports directory and wrapper-log directory exactly as given above. List only direct regular files, newest first, with timestamp and byte size. Use bounded inspection patterns:

   ```bash
   reports="$HOME/.local/share/lutris/prefixes/ableton-live11/drive_c/users/istvan/AppData/Roaming/Ableton/Live Reports"
   find "$reports" -maxdepth 1 -type f -printf '%T@\t%s\t%f\n' | sort -nr | head -n 10

   wrapper_logs="/home/istvan/ableton-logs"
   find "$wrapper_logs" -maxdepth 1 -type f -name 'ableton_log_*.txt' -printf '%T@\t%s\t%f\n' | sort -nr | head -n 1
   ```

2. If either location is missing or has no matching files, state that and continue with the available source. Ask for the missing source only if it is needed to answer the question.
3. Read the selected report or wrapper log using the smallest useful range. Identify the format before interpreting it: text log, XML, JSON, minidump, archive, or another binary format.
4. For Live Reports, extract only relevant evidence such as timestamp, Live version, Wine version, exception code or signal, faulting thread, faulting module, stack frames, loaded plug-ins, audio driver, and recently opened document or set references. For wrapper logs, focus on lines around the launch/crash time that identify Wine/DXVK/graphics/audio initialization, explicit errors or exceptions, and process termination; do not treat routine `fixme` or isolated warnings as crash evidence by themselves. For binary reports, report metadata and identify an appropriate local, read-only inspection tool before attempting deeper parsing.
5. Correlate sources by timestamps and Live version. Account for timezone differences, missing timestamps, or multiple launches; state when the crash window cannot be aligned confidently. Compare reports only for repeated signatures, modules, exception codes, or timing. Treat repeated patterns and cross-log timing as correlation, not proof.
6. Produce a concise report with these sections when evidence exists:
   - `Observed`: direct report facts and filenames.
   - `Assessment`: likely failure class and confidence.
   - `Likely contributors`: ranked hypotheses tied to report evidence.
   - `Next diagnostic step`: one lowest-risk, reversible check.
   - `Recovery`: only when the report supports a specific, safe action.

## Interpretation Guide

- A faulting Windows plug-in module suggests an individual plug-in compatibility issue; do not generalize it to WineASIO without evidence.
- A Wine, DXVK, Vulkan, or graphics-driver module suggests a graphics compatibility path; collect its version and repeatability before changing configuration.
- A WineASIO, JACK, PipeWire, ALSA, or USB-audio reference suggests an audio-path issue; compare it against the active audio configuration and retain the exact error text.
- A Live document or database reference near the failure can indicate a set-specific problem. Recommend opening a fresh empty set as a reversible discriminator before altering the original set.
- A report without stack or module data is inconclusive. State that limitation and prefer reproducing once with the existing Ableton wrapper log rather than enabling broad debug logging.
- Wrapper logs often contain routine Wine `fixme` messages, DXVK informational output, and startup warnings. Treat these as relevant only when they are temporally linked to a clear failure or repeat with the same crash signature; a wrapper log ending without an explicit process exit is not proof of the faulting component.

## Completion

Do not make repairs as part of this skill. After analysis, ask whether the user wants the recommended diagnostic or repair performed.