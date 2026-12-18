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

### 1. Сваляне

```sh
git clone https://github.com/Elsys-DevOps-Club/ventoy-sticks.git
cd ventoy-sticks
./stick.sh <флашка>
```

Ventoy и ISO-тата отиват в `downloads/`. Прекъснато сваляне продължава оттам,
където е спряло, а вече свалените файлове се пропускат.

### 2. Ventoy на флашката

```sh
lsblk -o NAME,SIZE,MODEL
sudo downloads/ventoy-1.1.19/Ventoy2Disk.sh -i /dev/<устройство>
```

`<устройство>` е флашката от списъка на `lsblk`, цялото устройство (`sdb`), а не
дял от него (`sdb1`).

> [!CAUTION]
> Всичко на `<устройство>` се изтрива. Устройството се проверява по размер и модел
> преди командата.

Флашката получава дял с име `Ventoy`. Secure Boot е включен по подразбиране;
за GPT вместо MBR се добавя `-g`.

### 3. Тема и ISO-та

```sh
lsblk -o NAME,LABEL,MOUNTPOINTS
./stick.sh <флашка> <път-до-дяла>
```

`<път-до-дяла>` е от колоната `MOUNTPOINTS` на реда с `LABEL` `Ventoy`.

> [!TIP]
> Ако дялът не е монтиран, се монтира на ръка, с текущия потребител като собственик:
> ```sh
> sudo mount -o uid=$(id -u),gid=$(id -g) /dev/<устройство>1 /mnt
> ./stick.sh <флашка> /mnt
> sudo umount /mnt
> ```

Флашката е готова, след като `stick.sh` изпише `done`.

## Windows

Нужни са Git и aria2:

```bat
winget install Git.Git aria2.aria2
```

> [!TIP]
> След `winget` се отваря нов терминал, за да се видят новите команди.

### 1. Сваляне

```bat
git clone https://github.com/Elsys-DevOps-Club/ventoy-sticks.git
cd ventoy-sticks
.\stick.bat <флашка>
```

Ventoy и ISO-тата отиват в `downloads\`. Прекъснато сваляне продължава оттам,
където е спряло, а вече свалените файлове се пропускат.

> [!NOTE]
> Архивите се отварят с вградения в Windows `tar`. Ако той не се справи с `.7z`,
> `stick.bat` казва това и е нужен 7-Zip: `winget install 7zip.7zip`.

### 2. Ventoy на флашката

Стартира се `downloads\ventoy-1.1.19\Ventoy2Disk.exe`, в **Device** се избира
флашката и се натиска **Install**.

> [!CAUTION]
> Всичко на избраното устройство се изтрива. Устройството се проверява по размер
> и име преди **Install**.

Флашката получава дял с име `Ventoy`.

### 3. Тема и ISO-та

```bat
.\stick.bat <флашка> <буква>:\
```

`<буква>` е буквата на дяла `Ventoy` в File Explorer, например `E`.

Флашката е готова, след като `stick.bat` изпише `done`.

## Обновяване

> [!IMPORTANT]
> `stick.sh` и `stick.bat` не трият нищо от флашката. След обновяване на repo-то
> ISO-тата от предишната версия остават в менюто и се трият на ръка от дяла `Ventoy`.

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
