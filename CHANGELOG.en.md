# Changelog

简体中文 · [English](CHANGELOG.en.md)

This file follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and version numbers follow [Semantic Versioning](https://semver.org/). Historical entries are compiled from Git commits and release notes.

## [Unreleased]

### Added

- Bilingual README (`README.md` / `README.en.md`) and bilingual troubleshooting docs.
- `CONTRIBUTING.md`: contribution workflow, commit convention, and version tag rules.
- `SECURITY.md`, Issue form templates, and a pull request template.
- `.editorconfig`, `.gitattributes`, `.gitignore`, and other baseline configuration.
- Chinese and English versions of this changelog.

### Changed

- Unified document naming and directory layout; the script stays at the repository root and download links remain unchanged.
- Corrected the drag-into-Terminal instructions: use `bash <path>` so no executable bit is needed.
- Replaced the hard-coded username in the LaunchAgent example with a generic placeholder.

### Fixed

- No script behavior changes (the script is byte-for-byte unchanged).

## [0.2.0] - 2026-08-15

### Fixed

- Corrected the launch path: `open -a` used to produce a nested `CrossOver.app/CrossOver.app` (`NSCocoaErrorDomain 260`). The script now detects the `.app` and passes it directly.
- Detect the sandboxed plist path used by CrossOver 26+ before falling back to the legacy non-sandboxed path, so updates are not silently skipped.
- Replaced `pkill -9 CrossOver` with a graceful AppleScript quit, with `killall` / `pkill -f` fallbacks and up to 10 seconds of waiting.
- `plutil` failures now exit with code 1 instead of printing a warning only.
- Added `shopt -s nullglob` to Bottle loops to avoid literal glob patterns in empty directories.

### Changed

- Launch failures now exit with an error and print the real path; error messages go to stderr.

### Documentation

- Added the "Actual plist location" section with the sandbox path table.
- Updated the sample log and the stable-path note for scheduled runs.

## Earlier history (no tag)

- 2026-11-08: Added the MIT License and linked it from the README.
- 2026-07-21: Initial script, README usage guide, and documentation revisions.
