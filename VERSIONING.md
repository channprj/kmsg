# VERSIONING

`kmsg` uses a head-plus-week release version (HeadVer2).

## Source of truth

- The canonical version lives in the repo-root `VERSION` file.
- `VERSION` stores the version **without** the leading `v`.
- Git release tags use `v{VERSION}`.
- `.headver2` holds the head, the time zone, and the last issued version.

Example:

```text
VERSION      -> 2.2653.0
Git tag      -> v2.2653.0
CLI version  -> 2.2653.0
```

## Format

Version format:

```text
{head}.{yearweek}.{patch}
```

Tag format:

```text
v{head}.{yearweek}.{patch}
```

Field rules:

- `head`: whole number, at least `1`. A person raises it to signal a breaking or milestone release. It never goes down.
- `yearweek`: four digits, the last two of the ISO 8601 week-numbering year followed by the two-digit ISO week (`01` to `53`). It changes on Monday at 00:00 in the `Asia/Seoul` time zone, not on 1 January: Friday 2027-01-01 is still `2653`, and Monday 2027-01-04 is `2701`.
- `patch`: `0` for the first version issued in a `yearweek`, then `1` more for each later version in the same `yearweek`. Only a new `yearweek` restarts it; raising `head` does not.

Versions compare by `head`, then `yearweek`, then `patch`, as integers.

Examples:

- `2.2653.0`
- `2.2653.9`
- `3.2701.1`

Invalid examples:

- `2.265.0`
- `2.2654.0`
- `2.2653.01`
- `0.2653.0`
- `v2.2653.0` in `VERSION` file

## Operational rules

- Issue a version before creating a release tag.
- A version is issued once. Skipping a number is fine; repeating one is not.
- New release tags must match `v{head}.{yearweek}.{patch}`.

## Bumping the version

Do **not** hand-edit `VERSION`. Use the `make` targets below. They issue the
next version with `sh scripts/headver2.sh bump`, write it to `VERSION`, commit
`VERSION` and `.headver2` as `chore(release): v<version>`, and create the
annotated `v<version>` tag.

```bash
make version          # print the last issued version (read-only)
make release          # release: same week -> patch+1, new week -> patch=0
make release-major    # head release: raise head by one, then release
make release-push     # release, then `git push --follow-tags` (triggers the release workflow)
```

`head` is stored in `.headver2`; `make release-major` raises it. To preview the
next version without writing anything:

```bash
sh scripts/headver2.sh next
```

The script refuses to issue a version in an earlier week than the last one, and
the release targets refuse to recreate an existing tag. Pushing the `v<version>`
tag triggers `release.yml` (universal binary build + GitHub release + Homebrew
tap sync).

## Compatibility notes

- Build-time version generation validates the `{head}.{yearweek}.{patch}` format directly from `VERSION`.
- Release automation resolves the Git tag from `VERSION` as `v{VERSION}`.
- Published releases also carry tags with a six-digit date in the middle (such as `v1.261128.2`) and semver tags (such as `v0.4.0`). Homebrew tap sync reads them and ranks every `v{head}.{yearweek}.{patch}` release above them.
- A manual run of the release workflow also accepts a six-digit-date tag, to rebuild that release from its own commit.
