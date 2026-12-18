# ventoy-sticks

[![Ventoy](https://img.shields.io/badge/Ventoy-1.1.19-0E4F90)](https://github.com/ventoy/Ventoy/releases/tag/v1.1.19)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow)](LICENSE)

Готови флашки с [Ventoy](https://www.ventoy.net) и подбрани Linux дистрибуции.

Ventoy държи много ISO-та на една флашка и при boot показва меню, от което се
избира кое да тръгне. Така различни дистрибуции могат да се пробват една след друга, без флашката да се записва наново.

| Флашка | Какво има | Размер на флашка |
|---|---|---|
| `desktop` | Fedora Workstation, Linux Mint | 8 GB |
| `server` | Debian, Alpine, Rocky Linux | 4 GB |
| `rescue` | SystemRescue, Memtest86+ | 4 GB |
| `exotic` | Arch Linux, NixOS, NetBSD | 8 GB |

На всяка има още KolibriOS, netboot.xyz и FreeDOS. Всеки файл се сваля от
официалния си източник и се проверява по hash.

В командите по-долу `<флашка>` е едно от `desktop`, `server`, `rescue` и `exotic`.

## Linux

Нужни са `git`, `aria2`, `unzip` и `7z`:

```sh
sudo dnf install git aria2 unzip 7zip      # Fedora
sudo apt install git aria2 unzip 7zip      # Debian, Ubuntu
```

Флашката се включва и се намира в списъка:

```sh
lsblk -o NAME,SIZE,MODEL,TRAN
```

`<устройство>` е цялата флашка (`sdb`), а не дял от нея (`sdb1`). Една команда
сваля всичко, слага Ventoy и копира темата и ISO-тата:

```sh
git clone https://github.com/Elsys-DevOps-Club/ventoy-sticks.git
cd ventoy-sticks
./stick.sh <флашка> /dev/<устройство>
```

> [!CAUTION]
> Ако на флашката още няма Ventoy, всичко на `<устройство>` се изтрива.
> `Ventoy2Disk.sh` пита два пъти; преди `y` устройството се проверява по размер и модел.

Флашката е готова, след като `stick.sh` изпише `done`.

## Windows

Нужни са Git и aria2:

```bat
winget install Git.Git aria2.aria2
```

> [!TIP]
> След `winget` се отваря нов терминал, за да се видят новите команди.

`<буква>` е буквата на флашката в File Explorer, например `E`. Една команда сваля
всичко, слага Ventoy и копира темата и ISO-тата:

```bat
git clone https://github.com/Elsys-DevOps-Club/ventoy-sticks.git
cd ventoy-sticks
.\stick.bat <флашка> <буква>:
```

> [!CAUTION]
> Ако на флашката още няма Ventoy, всичко на нея се изтрива. `stick.bat` показва
> името и размера на устройството и продължава само след `YES`. Windows иска
> разрешение за `Ventoy2Disk.exe`.

> [!NOTE]
> Архивите се отварят с вградения в Windows `tar`. Ако той не се справи с `.7z`,
> `stick.bat` казва това и е нужен 7-Zip: `winget install 7zip.7zip`.

Флашката е готова, след като `stick.bat` изпише `done`.

## Стартиране

Флашката се избира от boot менюто на компютъра (клавишът зависи от производителя,
например `F12`, `F11` или `Esc`). Ventoy показва менюто с дистрибуциите.

> [!IMPORTANT]
> При включен Secure Boot първото стартиране на всеки компютър показва синия екран
> на MokManager. Там ключът на Ventoy се добавя веднъж: **Enroll key from disk** →
> `VTOYEFI` → `ENROLL_THIS_KEY_IN_MOKMANAGER.cer` → **Continue** → **Yes** → **Reboot**.
> След това всички ISO-та от менюто тръгват и с включен Secure Boot.

> [!TIP]
> Ако вместо синия екран излезе грешка, в настройките на фърмуера се включва
> `Allow Microsoft 3rd Party UEFI CA`. Ако и това не помогне, Secure Boot се изключва.

> [!NOTE]
> Редовете с `(BIOS)` в менюто, KolibriOS и FreeDOS, тръгват само в Legacy BIOS
> (CSM). На компютър само с UEFI се виждат, но не тръгват.

## Сваляне и обновяване

Без устройство или буква (`./stick.sh <флашка>`, `.\stick.bat <флашка>`) командата
само сваля в `downloads/`. Прекъснато сваляне продължава оттам, където е спряло,
а вече свалените файлове се пропускат.

След `git pull` същата команда обновява флашката: Ventoy остава, темата се заменя,
а ISO-тата, които вече са на нея, не се копират наново.

> [!NOTE]
> Менюто показва само ISO-тата на флашката от repo-то, в техния ред. ISO-та от
> предишна версия или добавени на ръка не се виждат, но заемат място и се трият
> на ръка от дяла `Ventoy`.

## Лиценз

[MIT](LICENSE), без чуждите материали по-долу и без надписа и логото на DevOps
клуба, които са на клуба, всички права запазени.

| Какво | Лиценз |
|---|---|
| JetBrains Mono, шрифтът на менюто и текста във фоновете | SIL OFL 1.1, копие до шрифта |
| Space Grotesk, заглавията във фоновете | SIL OFL 1.1 |
| Simple Icons, иконките на дистрибуциите | CC0 1.0; марките са на съответните проекти |
| Tabler Icons, иконките на Memtest86+ и FreeDOS | MIT |
| Material Design Icons, иконките във фона на exotic | Apache 2.0 |
| Логото на netboot.xyz, прецветено | от `netbootxyz/netboot.xyz-docs`, лиценз не е посочен |
| Логата на SystemRescue и KolibriOS | марки на съответните проекти |
