# Kernel patches

This directory contains AstraXNU-authored patches against the pinned XNU source.

## Rules

- Use numbered, descriptive names, for example `0001-build-foundation.patch`.
- Keep each patch focused on one logical change.
- Add every applicable patch to `series` in the exact order it must be applied.
- Do not add a patch until it has been reviewed and tested against a freshly
  assembled tree.
- Preserve Apple copyright and license notices in modified upstream files.

The initial series is intentionally empty. Phase 1 establishes reproducible
source handling; platform changes come only after the Phase 2 investigation.
