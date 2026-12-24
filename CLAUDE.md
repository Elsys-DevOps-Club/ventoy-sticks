# CLAUDE.md

Ventoy sticks of the TUES DevOps club: `desktop`, `server`, `rescue`, `exotic`.
The repo is the source of truth for a stick: config, theme, and pinned downloads. It is for
anyone who wants to try several Linux distributions from one stick and get to know Ventoy;
the README is a user guide only, technical detail lives here.
Prose in the README is Bulgarian and addresses the reader with a polite "вие", never "ти".
The owner rewrote parts of it by hand; the slang ("larper", "Windons PE") is deliberate, do
not smooth it out. Commit subjects, identifiers and code comments are English.

The remote is `Elsys-DevOps-Club/ventoy-sticks`, public. Do not change its visibility or
description; the owner does that. The README opens straight with
what Ventoy is, no tagline.

## Layout

- `ventoy/theme/` is copied 1:1 to `/ventoy/theme` on the stick; `sticks/<s>.json` becomes
  `/ventoy/ventoy.json`. There is no build step.
- `metalink/` says what to download, `aria2.conf` how. `stick.sh` / `stick.bat` pick
  `.meta4` files, run `aria2c`, unpack, and, given a disk (`/dev/sdX`) or drive (`E:`),
  install Ventoy if the disk has no `Ventoy` partition, then copy. A directory instead of
  a disk only copies.
- Install goes through Ventoy's own tools: `Ventoy2Disk.sh -i -g` (needs `parted`, asks
  twice, refuses a disk that already has Ventoy) and
  `Ventoy2Disk.exe VTOYCLI /I /Drive:E: /GPT` (no prompt of its own, so `stick.bat` asks
  for `YES`; result in `cli_done.txt`, `0` is success, and
  `log.txt` next to the exe). Both scripts refuse the disk the system runs from; never
  pass `-I`/`/NoUSBCheck` or anything that skips Ventoy's checks.
- Ventoy goes on with GPT and Secure Boot support. The sticks target UEFI, and per Ventoy's
  docs (`doc_mbr_vs_gpt.html`) GPT has no compatibility issues there, while some UEFI
  firmware ignores MBR disks. The price is some Legacy BIOS machines that refuse GPT.
  Never drop `-g`/`/GPT` or pass `-S`/`/NoSB`. The style is set only at install, so sticks
  made earlier stay MBR until reinstalled.
  With Secure Boot, Ventoy's key is enrolled once per machine (README), after which Ventoy
  boots every EFI file unchecked, so unsigned ISOs (Arch, NixOS, NetBSD) work too.
- Every ISO must have a UEFI El Torito entry; BIOS-only systems (KolibriOS, FreeDOS) do
  not go on a stick. Check with `xorriso -indev X.iso -report_el_torito plain`.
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
- Licensing follows REUSE: `REUSE.toml` says which file is under what, `LICENSES/` holds the
  texts, `reuse lint` must pass. No per-file headers. The default is MIT; a third-party asset
  gets its own annotation with the upstream copyright and a license checked at the source,
  and so does every background or screenshot it is drawn into. In `REUSE.toml` the last
  matching annotation wins. Only the club's logo is reserved
  (`LicenseRef-Elsys-DevOps-Club`); the designs are free and the README encourages variants.
  The root `LICENSE` stays for GitHub's license detection.
- The netboot.xyz logo is Apache-2.0 (same logo in their `webapp` repo). SystemRescue states
  no license for its logo, hence `LicenseRef-SystemRescue-Logo`.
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
  `common/X.iso`; an archive is named after the ISO inside it (`X.iso.zip`).
- ISO names must contain a `menu_class` key of their stick, and a stick's ISO count must fit
  the rows of its theme.
- Each `sticks/<s>.json` has `image_list` (a whitelist; Ventoy then sorts by its order: the
  stick's own ISOs, then the common ones) and `menu_alias` with a readable name and version
  for every ISO. Both use `/<ISO name>` exactly as in `metalink/`.
- GRUB draws a row as `item_height` plus the pixmap borders around it, puts the icon right
  after the left border, and fits `(height + item_spacing - 2*item_padding - top/bottom
  borders) / (item_height + item_spacing)` rows. So: `item_padding = 0`, no top/bottom
  slices, and slices exactly `item_height` tall. desktop/rescue/exotic have only
  `select_w.png` (34px, the bar at x 4-7); server keeps its rack-unit `item_`/`select_`
  `w`/`c`/`e` slices. Old slices left on a stick are picked up, so the scripts replace the
  theme directory on copy.
- In the README every stick is an h3, `` `<stick>`: <what it is about> ``, followed by
  `screenshots/<stick>.png` and short flowing prose: what is on it, with a link to each
  distribution, and what it needs. The stick size is part of a sentence, never a table or
  a spec line. The images are 4K exports of the owner's claude.ai design, not captures of
  a running Ventoy; they are not copied to the stick.
- The README names the Ventoy version only in the badge; both `ventoy-*.meta4` pin the
  same version. Linux and Windows have separate README sections, one command each,
  with placeholders (`<флашка>`, `<устройство>`, `<буква>`) instead of guessed values.
- The README follows the reader's path and is written for someone new to Linux: numbered
  steps (choose, prepare, make, boot), then troubleshooting, updating, license. A warning
  comes before the command it is about, every step says how success looks, and terms are
  explained or left out. Only two callouts: erasing the stick and the Secure Boot screen.
  The numbered headings are linked by anchor, so renaming one means fixing its links.
- `stick.sh` is POSIX sh and LF; `stick.bat` is CRLF (`.gitattributes`). Keep them thin:
  download behaviour belongs in `aria2.conf`, not in the scripts.
- Badges: Ventoy in `#0E4F90` (from its logo), License MIT in shields' `yellow`.

## Bumping a version

1. In the `.meta4` file change `name`, `version`, `hash` and the URLs of the `<file>`.
   Take the hash from the project's official checksum file, never from a downloaded file.
2. The new name must still contain the stick's `menu_class` key (case-sensitive substring).
3. `./stick.sh <stick>` downloads and verifies it; `./stick.sh --dry-run` checks every URL.
4. Update `image_list` and `menu_alias` in `sticks/<s>.json` (path and version).
5. Update the stick sizes in the README prose if they cross a stick size (4/8/16 GB).
6. The images in `screenshots/` show the versions: ask the owner for a new export.

A new Ventoy version means both `ventoy-*.meta4` and the badge.

## Notes

- Rows per theme: desktop and rescue 5, server 6, as drawn into the backgrounds; exotic
  shows 3 and scrolls, with a 4px `#5B6577` thumb (`scroll_thumb_c.png`, transparent
  `scroll_frame_c.png`), which GRUB draws only when there are more entries than rows.
  The 3 rows are deliberate, for the balance of the picture; do not add a fourth.
- `.pf2` and GRUB geometry come from Ventoy's GRUB 2.04 fork:
  `GRUB2/MOD_SRC/grub-2.04/grub-core/gfxmenu/gui_list.c` in `ventoy/Ventoy`.
- Server's selected rack unit is #326CE5-blue; blue icons (Debian) blend into it.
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
match the ISO names in `metalink/common.meta4` and `metalink/<s>.meta4`. `reuse lint` passes. After touching
`metalink/`, `aria2.conf` or the scripts, run `./stick.sh --dry-run` and download at least
the changed sticks. `stick.bat` cannot run here; say so when it changes.
