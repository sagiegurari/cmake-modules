# AGENTS.md

## Project
cmake-modules — Reusable cmake utilities for C projects. Language: CMake.

## Commands
- Build: `n/a (CMake modules)`
- Test: `CI / downstream C repo builds`
- Lint/format: `n/a` (zero warnings)

## Rules
- No workarounds, fix root cause. Add regression tests.
- All CI green before merge; skipped job = not green. CI cancels only PR runs, ignores tags; publish never cancels.
- Changelog entry for every change; thanks only PR contributors, never issue authors.
- Badges: dynamic only, single line. No static badges.
- Generated files: edit template/source, not generated output.
- Dependencies: latest compatible; audit runtime and dev separately.
- Verify issue is real before fixing; comment fixed-in version and close fixed issues. Report before closing any PR.

## Release
Branch named by target version, CHANGELOG.md dated, merge when CI green, tag vX.Y.Z, GitHub release notes = changelog bullets.

## Repo specifics
No version pinning of cmake-modules or lower C libraries — downstream clones master HEAD. Work bottom-up through dependency tree.
