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

## Package and source versions

Keep `## Version: @project-version@` in the TOC. Packager replaces it with the release tag or development build version. Both workflows name ZIPs and upload labels `ElvUI_SplitActionBars-{project-version}`.

Unpackaged source displays `X-PreviousVersion` followed by `-git` in ElvUI's plugin version listing. For example, a source checkout based on release `2.1` displays `2.1-git`. Packaged versions keep their full version, including prerelease suffixes and development commit information. A leading `v` is removed for display.

After successful publishing, a separate job checks out current `main` and updates only `X-PreviousVersion`. Stable numeric tags, optionally prefixed with `v`, advance this fallback. Prerelease tags leave it unchanged. The updater checks the latest reachable stable release by history, preventing an older queued job or unrelated release branch from replacing the current fallback.

The source update runs even if a later announcement fails. Updates are serialized and pushed without force as `chore(internal)` commits, which are excluded from release notes. Repository rules must permit the Actions bot to push to `main`. A rejected push fails visibly; published packages remain intact. After resolving the rejection, rerun only the source-version job.

Run `python .github/scripts/test_update_source_version.py` for isolated Git-history tests, including stale jobs, prereleases, branch reachability, and TOC preservation. Run `python .github/scripts/update_source_version.py --tag TAG` to update an eligible local fallback without committing or pushing.
