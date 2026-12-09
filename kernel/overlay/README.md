# XNU source overlay

Place AstraXNU-authored files that do not exist in upstream XNU under
`xnu-root/`, preserving the path they should have inside the assembled XNU
source tree.

For example, a future file intended for `osfmk/arm64/` would live under
`xnu-root/osfmk/arm64/`.

New files may also require entries in upstream build manifests. Overlay files
are copied after upstream checkout and patch application. Do not copy proprietary
Apple binaries, firmware, or operating-system images here.
