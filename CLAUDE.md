# CLAUDE.md

Ventoy sticks of the TUES DevOps club: `desktop`, `server`, `rescue`, `exotic`.
The repo is the source of truth for a stick: config, theme, and pinned downloads. It is for
anyone who wants to try several Linux distributions from one stick and get to know Ventoy;
the README is a user guide only, technical detail lives here.
Prose in the README is Bulgarian and impersonal: headings like "Как се прави флашка", never
addressing the reader with "ти". Commit subjects, identifiers and code comments are English.

The remote is `Elsys-DevOps-Club/ventoy-sticks`, private for now. Do not change its
visibility; the owner does that.

## Layout

- `ventoy/theme/` is copied 1:1 to `/ventoy/theme` on the stick; `sticks/<s>.json` becomes
  `/ventoy/ventoy.json`. There is no build step.
- `metalink/` says what to download, `aria2.conf` how. `stick.sh` / `stick.bat` only pick
  `.meta4` files, run `aria2c`, unpack, and copy to a stick.
- `src/` holds the sources (SVG icons, TTF) of the generated PNG icons and `.pf2` fonts.
- No CI and no Git LFS: binaries are plain git blobs, so a GitHub ZIP download works.
- No explanatory comments in code, configs or metalink files; the README and this file
  carry the explanations.

## Commits

- Conventional Commits, subject line only.
- No body, no trailers: no `Co-Authored-By`, no "Generated with".
- Stage paths explicitly; never `git add -A`.

## Invariants

- `downloads/` is never committed, nor are ISOs.
- `LICENSE` is MIT for the repo; the README's license table lists every third-party asset
  and the club's own marks, which are excluded. Adding an asset means adding a row.
- `.pf2` files are committed and generated from `src/fonts/` only when the font or a size
  changes (`grub2-mkfont -s <size>`; output is deterministic). The OFL text sits next to them
  because it travels to the stick with the fonts.
- Icons live in `ventoy/theme/<s>/icons/`, where GRUB looks for them, at the theme's
  `icon_width`. Copies of one icon at one size must be identical across themes.
- `theme.txt` positions are pixels for 1920x1080 and match `background.png`.
  Changing one without the other breaks the menu alignment.
- Colors are the club palette only: `#0B1220 #326CE5 #FFFFFF #5B6577 #A9B4C7 #7FA6F2`.
- Every `<file>` in `metalink/` has one sha-256/sha-512 hash and only URLs that serve that
  exact file now (aria2 downloads parts from all of them at once, and prints an ERROR for
  every URL that fails, even when another one works): official sources only. Names are `<stick>/X.iso` or
  `common/X.iso`; an archive is named after the ISO inside it (`X.iso.zip`, `X.iso.7z`).
- ISO names must contain a `menu_class` key of their stick, and a stick's ISO count must fit
  the rows of its theme.
- The README names the Ventoy version in the badge and in both guides; both
  `ventoy-*.meta4` pin the same version. Linux and Windows have separate README sections,
  with placeholders (`<флашка>`, `<устройство>`, `<път-до-дяла>`, `<буква>`) instead of
  guessed values, and GitHub callouts for destructive or easy-to-miss steps.
- `stick.sh` is POSIX sh and LF; `stick.bat` is CRLF (`.gitattributes`). Keep them thin:
  download behaviour belongs in `aria2.conf`, not in the scripts.
- Badges: Ventoy in `#0E4F90` (from its logo), License MIT in shields' `yellow`.

## Bumping a version

1. In the `.meta4` file change `name`, `version`, `hash` and the URLs of the `<file>`.
   Take the hash from the project's official checksum file, never from a downloaded file.
2. The new name must still contain the stick's `menu_class` key (case-sensitive substring).
3. `./stick.sh <stick>` downloads and verifies it; `./stick.sh --dry-run` checks every URL.
4. Update the stick sizes in the README table if they cross a stick size (4/8/16 GB).

A new Ventoy version means both `ventoy-*.meta4`, the badge, and the `Ventoy2Disk` paths in
both README guides.

## Notes

- Without `menu_alias` the Ventoy menu shows file names; adding it needs exact ISO paths.
- Rows per theme: desktop and rescue 5, server and exotic 6.
- Regenerate fonts only when the font or a size changes:
  `grub2-mkfont -s 16 -o ventoy/theme/fonts/jbm-16.pf2 src/fonts/JetBrainsMono-Regular.ttf`
  (`grub-mkfont` on Debian/Ubuntu), same for 26.
- When `--dry-run` shows ERR for a retired release, either bump it or replace the URL with
  the archive path: Debian `cdimage.debian.org/cdimage/archive/<ver>/`, Fedora
  `archives.fedoraproject.org/pub/archive/fedora/linux/releases/<ver>/`, Rocky
  `dl.rockylinux.org/vault/rocky/<ver>/`, NetBSD `archive.netbsd.org/pub/NetBSD-archive/NetBSD-<ver>/`.
  Never add an archive URL before the release is actually there.

## Verify

Every `sticks/*.json` parses, its paths exist under `ventoy/`, and its `menu_class` keys
match the ISO names in `metalink/common.meta4` and `metalink/<s>.meta4`. After touching
`metalink/`, `aria2.conf` or the scripts, run `./stick.sh --dry-run` and download at least
the changed sticks. `stick.bat` cannot run here; say so when it changes.
