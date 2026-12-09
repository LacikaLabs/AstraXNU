# AstraXNU kernel source foundation

This directory defines how AstraXNU tracks and prepares Apple's public XNU source.
It is a source-management foundation, not a device port and not a bootable kernel.

## Pinned upstream

The exact upstream repository, tag, and commit are recorded in [UPSTREAM](UPSTREAM).
The commit hash is authoritative: assembly refuses to continue if the fetched tag
does not resolve to that exact revision.

## Layout

- `UPSTREAM` — immutable upstream source pin for this baseline.
- `patches/series` — ordered list of AstraXNU patch files.
- `patches/` — tracked changes to existing upstream files.
- `overlay/xnu-root/` — new files to add to the assembled XNU source tree.
- `assemble.sh` — prepare a clean source tree from the pinned upstream.
- `export.sh` — export tracked modifications from an assembled tree as a patch.
- `verify.sh` — validate metadata, patch ordering, and patch file presence.

## Requirements

Git and a POSIX-compatible shell are required. The scripts do not install packages,
flash devices, modify boot partitions, or build a kernel.

## Prepare a source tree

From the repository root:

```sh
./kernel/verify.sh
./kernel/assemble.sh
```

By default, the assembled source is placed at `build/xnu`. Pass a different
destination as the first argument:

```sh
./kernel/assemble.sh /path/to/clean-xnu-worktree
```

The destination must not already exist. Review the output before making changes.

## Patch workflow

1. Make and test a focused change in an assembled XNU worktree.
2. Export tracked modifications with `./kernel/export.sh /path/to/worktree /path/to/change.patch`.
3. Review the patch carefully, then place it in `kernel/patches/`.
4. Add its filename to `kernel/patches/series` in application order.
5. Run `./kernel/verify.sh` and assemble a fresh tree to confirm the series applies.

New source files belong under `kernel/overlay/xnu-root/` and must be registered
in the relevant upstream build manifests where required. The export script only
captures tracked modifications; it does not package untracked files.

## Engineering rules

- Keep Apple upstream changes separate from AstraXNU additions.
- Use small, reviewable patches with clear purposes.
- Preserve upstream copyright and license notices.
- Do not claim hardware support from host-only tests.
- Do not label a source tree as bootable until it has been built and tested on
  the stated target with reproducible evidence.

## Licensing

Apple's XNU source is distributed under the Apple Public Source License (APSL),
version 2.0. AstraXNU's repository-level license does not replace or relicense
upstream Apple files. Preserve their notices and review the applicable license
obligations before redistributing modified XNU source.
