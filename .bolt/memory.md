# Project memory

## Product intent & audience

- Clone of a GitHub "debloat" repository focused on Windows system optimization.
- End users: Windows PC owners seeking to remove bloatware / optimize system performance.
- Deliverable is a set of PowerShell scripts plus any accompanying docs/readme.

## Brand personality & voice

- Technical, utilitarian, no established brand identity yet.
- Communication is direct and informational.

## Visual design & UX direction

- No UI layer inferred — project is script-and-doc based, not a visual application.
- If a UI is later added, prefer a simple, developer-tool aesthetic; no current design tokens, colors, or typography chosen.

## Decisions, constraints & rationale

- Repository files are already fully present in the Bolt workspace; no clone step pending.
- Workspace blocks all git commands — cannot init, commit, or push from here.
- Runtime mismatch: scripts target Windows PowerShell, but Bolt environment is Linux, so scripts cannot be executed or tested here.
- File persistence and version recovery rely on Bolt's automatic save and Version History (clock icon in header).
- User said "Do it" with no prior pending action, so assistant flagged ambiguity rather than guessing.

## Open questions & assumptions

- User's actual goal remains unclear: run scripts, review/translate them, build a UI wrapper, or connect to GitHub?
- Assuming the cloned repo content is the canonical source; no modifications made yet.
- No `.bolt/prompt` provided, so no explicit global instructions or constraints to honor beyond workspace limitations.