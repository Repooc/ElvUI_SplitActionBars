# Generated build notes

Development and release workflows generate `.release/CHANGELOG.md` before packaging. BigWigs Packager uses that file for new release notes, and both workflows save it with the package artifacts. Root `CHANGELOG.md` is historical and is not updated by the generator.

## Commit subjects

- `feat:` and `feat(scope):` appear under Added.
- `fix:` and `fix(scope):` appear under Fixed.
- `perf:` and `perf(scope):` appear under Improved.
- `(internal)` scopes, other prefixes, merge commits, and duplicate notes are omitted.
- `!` marks a breaking change. If no subjects match, notes say "Maintenance release."

Write commit subjects for players. The generator removes the prefix and scope but keeps the remaining text.

Version tags accept forms such as `2.2`, `v2.2`, or `2.2-beta.1`. Tagged builds use changes since the previous reachable version tag; development builds use changes since the latest reachable version tag. A first release includes matching commits from the full history. Both workflows fetch full history.

The generated file and Python caches are ignored by Git. Release notes are also written to the GitHub Actions job summary. Release announcements link to the GitHub release notes rather than the historical changelog.

## Local checks

Run `python .github/scripts/test_changelog.py` to test isolated Git histories and note filtering.

Run `python .github/scripts/changelog.py` to generate development notes in `.release/CHANGELOG.md`. The generator creates the output directory. This command only writes local notes; it does not package or publish the addon.

Tagged workflows publish packages. The release workflow passes the Actions `GITHUB_TOKEN` to packager as `GH_API_TOKEN` with `contents: write` permission so generated notes can accompany the GitHub release. Existing CurseForge, Wago, and community integration secrets remain in the workflows.
