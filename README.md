# ventoy-sticks

[![Ventoy](https://img.shields.io/badge/Ventoy-1.1.19-0E4F90)](https://github.com/ventoy/Ventoy/releases/tag/v1.1.19)
[![Git LFS](https://img.shields.io/badge/Git%20LFS-required-F64935?logo=gitlfs&logoColor=white)](https://git-lfs.com)

Ventoy флашките на DevOps клуба в ТУЕС. Repo-то описва флашката изцяло: тема,
иконки и точните версии на ISO-тата с checksum-и. Всяка флашка се прави от него
наново, без ръчно търсене на изтегляния.

| Флашка | ISO-та |
|---|---|
| `desktop` | Fedora Workstation, Linux Mint |
| `server` | Debian, Alpine, Rocky Linux |
| `rescue` | SystemRescue, Memtest86+ |
| `exotic` | Arch Linux, NixOS, NetBSD |

На всяка има още KolibriOS, netboot.xyz и FreeDOS. Версиите са в
[`manifest.txt`](manifest.txt).

## Как се прави флашка

Нужни са Linux, `git` с [Git LFS](https://git-lfs.com), `curl`, `make`, `unzip`,
`7z` и `grub-mkfont` (`grub-common` в Debian/Ubuntu) или `grub2-mkfont`
(`grub2-tools` във Fedora).

```sh
git lfs install                        # веднъж на машина, преди clone
git clone https://github.com/Elsys-DevOps-Club/ventoy-sticks.git
cd ventoy-sticks
```

### 1. Сваляне

```sh
scripts/fetch.sh desktop               # или server, rescue, exotic
```

Свалят се Ventoy и ISO-тата за флашката в `downloads/`. Всеки файл се проверява
по checksum-а от `manifest.txt`, а архивите се разархивират. При повторно пускане
вече свалените файлове се пропускат.

### 2. Ventoy на флашката

```sh
lsblk                                  # коя е флашката, напр. /dev/sdb
sudo downloads/ventoy-1.1.19/Ventoy2Disk.sh -i /dev/sdX
```

**Всичко на `/dev/sdX` се изтрива.** Флашката получава exFAT дял с име `Ventoy`.
По подразбиране таблицата на дяловете е MBR, а с `-g` е GPT. Secure Boot е
включен по подразбиране.

### 3. Тема и ISO-та

```sh
make desktop
cp -r build/desktop/ventoy downloads/desktop/*.iso /run/media/$USER/Ventoy/
sync
```

Пътят е там, където е монтиран дялът `Ventoy`. След `sync` флашката е готова.

Ако PNG файловете в clone-а са по няколкостотин байта, Git LFS не е изтеглил
съдържанието им. Оправя се с `git lfs pull`.

## `scripts/fetch.sh`

| Команда | Какво прави |
|---|---|
| `scripts/fetch.sh` | сваля всичко от `manifest.txt` |
| `scripts/fetch.sh desktop rescue` | Ventoy и ISO-тата на изброените флашки |
| `scripts/fetch.sh memtest nixos` | отделни файлове по `id` от `manifest.txt` |
| `scripts/fetch.sh ventoy` | само Ventoy |
| `scripts/fetch.sh list` | какво е закрепено и на кои флашки отива |
| `scripts/fetch.sh urls` | проверява дали всички адреси още отговарят, без сваляне |

`DOWNLOADS=/друг/път` сменя папката. В нея:

| Път | Какво е |
|---|---|
| `ventoy-<версия>/` | разархивиран Ventoy с `Ventoy2Disk.sh` |
| `iso/` | всяко ISO по веднъж |
| `<флашка>/` | hard link-ове: точно ISO-тата на тази флашка, нищо повече |
| `cache/` | архиви и недовършени изтегляния |

## Нова версия

1. В `manifest.txt` се сменят `name`, `checksum` и `url` на реда. Checksum-ът е от
   официалния checksum файл на проекта, не от свален файл.
2. `make check` проверява дали новото име още съвпада с `menu_class` ключа на
   флашката и дали ISO-тата се побират в темата.
3. `scripts/fetch.sh <id>` го сваля и проверява.

При нова версия на Ventoy се сменят и badge-ът, и пътят в стъпка 2 по-горе.
`make check` хваща разминаване.

Някои проекти местят старите версии в архив (Fedora, Debian, Rocky). Когато
`scripts/fetch.sh urls` покаже `GONE`, е време за нова версия.

## Структура

| Път | Какво е |
|---|---|
| `manifest.txt` | Ventoy и всички ISO-та: версия, адрес, checksum, на кои флашки отиват |
| `scripts/` | `fetch.sh` сваля, `check.sh` проверява консистентността (`make check`) |
| `sticks/<име>/ventoy.json` | тема, шрифтове и `menu_class` за флашката |
| `themes/<име>/` | `theme.txt`, `background.png`, 9-slice pixmap-и за редовете |
| `icons/src/` | SVG източници на иконките |
| `icons/56/`, `icons/36/` | PNG иконки: 56 px за desktop, rescue и exotic, 36 px за server |
| `fonts/` | JetBrains Mono, от който `make` прави `.pf2` за GRUB |

## Бележки

- Ventoy избира иконката по подниз от името на ISO-то (`menu_class`), като различава
  главни от малки букви. Затова `fetch.sh` записва ISO-тата с имената от `manifest.txt`.
- Позициите в `theme.txt` са в пиксели за 1920×1080. На друга резолюция менюто
  не съвпада с фона.
- Броят редове е фиксиран в темата: desktop и rescue по 5, server и exotic по 6.
- Без `menu_alias` менюто показва имената на файловете.

## Чужди материали

| Какво | Лиценз |
|---|---|
| JetBrains Mono (`fonts/`, текстът във фоновете) | SIL OFL 1.1, `fonts/OFL-JetBrainsMono.txt` |
| Space Grotesk (заглавията във фоновете) | SIL OFL 1.1 |
| Simple Icons (иконки на дистрибуциите) | CC0 1.0; марките са на съответните проекти |
| Tabler Icons (`memtest`, `freedos`) | MIT |
| Material Design Icons (иконките във фона на exotic) | Apache 2.0 |
| Логото на netboot.xyz (прецветено) | от `netbootxyz/netboot.xyz-docs`, лиценз не е посочен |
| Логата на SystemRescue и KolibriOS | марки на съответните проекти |

Надписът и логото на DevOps клуба са на клуба, всички права запазени.
