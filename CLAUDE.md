# CLAUDE.md

Ventoy themes for the TUES DevOps club prize sticks: `desktop`, `server`, `rescue`, `exotic`.
Prose in the README is Bulgarian and impersonal: headings like "Как се прави флашка", never
addressing the reader with "ти". Commit subjects, identifiers and code comments are English.

## First push: history in stages

The files arrive as one archive, but the history must not appear as a single commit.
Create the repo in this order, one commit per step, and push only after all six exist.

1. `git lfs install` (once per machine), then `git init`.
2. `README.md NOTICE.md .gitattributes .gitignore Makefile CLAUDE.md`
   -> `chore: scaffold ventoy themes repo with git lfs`
3. `fonts/ icons/` -> `feat: add fonts and icon set`
4. `themes/desktop/ sticks/desktop/` -> `feat(desktop): add desktop theme`
5. `themes/server/ sticks/server/` -> `feat(server): add server theme`
6. `themes/rescue/ sticks/rescue/` -> `feat(rescue): add rescue theme`
7. `themes/exotic/ sticks/exotic/` -> `feat(exotic): add exotic theme`

`.gitattributes` must be in the first commit, before any PNG or TTF is added,
otherwise those files land in plain git instead of LFS. After step 7, check with
`git lfs ls-files` that every `*.png` and `*.ttf` is listed.

The remote is a private GitHub repo. Do not make it public, and do not create it
if it does not exist yet; ask.

## Commits

- Conventional Commits, subject line only.
- No body, no trailers: no `Co-Authored-By`, no "Generated with".
- Stage paths explicitly; never `git add -A` across steps.

## Invariants

- `build/` (from `make`) and `downloads/` (from `scripts/fetch.sh`) are never committed.
  Neither are `.pf2` files or ISOs.
- `theme.txt` positions are pixels for 1920x1080 and match `background.png`.
  Changing one without the other breaks the menu alignment.
- Colors are the club palette only: `#0B1220 #326CE5 #FFFFFF #5B6577 #A9B4C7 #7FA6F2`.
- The "Чужди материали" table in `README.md` lists every third-party asset.
  Adding an asset means adding a row. There is no separate NOTICE file.
- `manifest.txt` pins every download: Ventoy and each ISO, with versioned URL and checksum.
  ISO names in it must contain a `menu_class` key of each stick they go on, and each
  stick's ISO count must fit the rows of its theme. The README names the Ventoy version
  in the badge and the guide. `make check` enforces all of this.
- Badge colors are the projects' own: Ventoy `#0E4F90` (from its logo), Git LFS `#F64935`.

## Verify

`make check` must pass, and `make` must build all four sticks (needs `grub-mkfont` or
`grub2-mkfont`). After touching `manifest.txt` or `scripts/fetch.sh`, also run
`scripts/fetch.sh urls`, and fetch at least the changed ids.
