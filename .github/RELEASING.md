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

## Discord and community integrations

Release announcements use news channel `1164433316976537620`, the shared Repooc Reforged banner, Split ActionBars download links, and addon support channel `1266235308471488523`. The bot needs permission to view the news channel, send messages, embed links, and publish its messages there.

The sender includes generated release notes, truncates long notes with a full-release link, and disables mentions. After posting, it crossposts the message to following channels. Set repository variable `DISCORD_RELEASE_FORMAT` to `embed` (default) or `v2` for Components V2. Both formats use the same release information. Changing the variable affects future announcements.

`ANNOUNCER_BOT_TOKEN` enables release announcements. `DISCORD_COMMITS_WEBHOOK` enables development notifications after successful packaging and artifact upload. Missing secrets skip those optional steps. Development notifications retain all commit details, including internal commits; the changelog filter only affects player-facing notes.

`DEPLOY_REPOOC_ORG` enables the community website refresh. A missing hook skips the step, and a failed refresh is reported without blocking the announcement.

Run `python .github/scripts/test_announce_release.py` for payload and mocked send/crosspost tests. For an optional local payload preview, set `GITHUB_REF_NAME` and `GITHUB_REPOSITORY`, then run `python .github/scripts/announce_release.py --dry-run --format embed` or `--format v2`. Notes default to `.release/CHANGELOG.md`; `--changelog PATH` overrides this. Dry runs make no network requests.

Live crossposting, including Components V2, still needs an end-to-end check. If posting succeeds but crossposting fails, the sender reports the message ID and records it in the step outputs. Publish it manually or run the sender with `--message-id MESSAGE_ID`, the bot token, and news-channel environment variables to retry only crossposting. There is no automatic resend or format fallback because the original post may already exist. Rerunning the entire release job can post again.

## Workflow configuration

Both workflows use Ubuntu 24.04 and Checkout v6, matching FunStuff. A newer development push cancels an older run for the same branch. Release runs for the same tag are serialized without cancelling an active release. Source-fallback updates also retain their separate serialized job.

Configure repository secrets as follows:

- `CF_API_TOKEN`: CurseForge upload token. Existing `CF_API_KEY` is accepted as a fallback.
- `WAGO_API_TOKEN`: Wago upload token.
- `ANNOUNCER_BOT_TOKEN`: optional release announcement bot token.
- `DISCORD_COMMITS_WEBHOOK`: optional development notification webhook.
- `DEPLOY_REPOOC_ORG`: optional community website refresh hook.

Actions supplies `GITHUB_TOKEN`; the release job passes it as `GH_API_TOKEN` for GitHub publishing. Development builds use read-only repository permissions. The TOC retains CurseForge project `547225` and Wago project `WYK9eVKL`.

## Development commit messages

Branch builds use the addon-owned `.github/scripts/announce_commits.py` sender
with the existing `DISCORD_COMMITS_WEBHOOK` secret. These are ordinary webhook
messages: they are never published or crossposted and need no announcement bot.
Release publishing remains controlled by the separate release workflow.

`DISCORD_COMMITS_FORMAT` is a repository variable: `v2` (default) or `embed`.
Components V2 uses a branded container with addon/branch information, linked
commit titles, authors, short body excerpts, compare/build links, and a community
banner on the final part. Both formats use the same commit groups. All pushed
commit entries are included, including internal commits; long text is shortened
with links to full commits. The sender splits at five commits or the text budget,
whichever comes first, so large pushes do not exceed Discord's message limits.

HTTP failures fail the notification step. Rate-limit responses receive bounded
retries using Discord's retry delay; uncertain sends are not automatically retried.
Successful message IDs appear in logs and the Actions step summary. After a
partial failure, inspect Discord and resume using the original push event and
`--start-part N` from the error. Rerunning the whole job can duplicate earlier parts.
No automatic format fallback resends an uncertain message.

Run `python .github/scripts/test_announce_commits.py` for offline payload and
mocked-delivery tests. To preview payload JSON without secrets or network calls:

```sh
python .github/scripts/announce_commits.py --event push-event.json --addon-name "Split ActionBars" --dry-run
```

Add `--format embed` to inspect the alternate layout. Tests and dry runs never
send messages. Live webhook rendering still requires an actual branch build.
