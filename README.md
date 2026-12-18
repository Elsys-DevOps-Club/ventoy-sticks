# Ventoy теми — DevOps клуб ТУЕС

Четири Ventoy теми за наградните флашки: `desktop`, `server`, `rescue`, `exotic`.
Всяка флашка получава своя `/ventoy` директория с тема, иконки и `ventoy.json`.

## Изграждане

Нужни са `make` и `grub-mkfont` (`grub-common` в Debian/Ubuntu) или `grub2-mkfont`
(`grub2-tools` във Fedora). `make` намира което от двете има.

```sh
git lfs install      # веднъж на машина, преди clone
make                 # build/<флашка>/ventoy за четирите
make server          # само една
```

Съдържанието на `build/<флашка>/ventoy` се копира в корена на Ventoy дяла.

## Структура

| Път | Какво е |
|---|---|
| `themes/<име>/` | `theme.txt`, `background.png`, 9-slice pixmap-и за редовете |
| `sticks/<име>/ventoy.json` | тема, шрифтове и `menu_class` за конкретната флашка |
| `icons/src/` | SVG източници на иконките |
| `icons/56/`, `icons/36/` | PNG иконки: 56 px за desktop/rescue/exotic, 36 px за server |
| `fonts/` | JetBrains Mono, от който `make` прави `.pf2` за GRUB |

PNG и TTF файловете са в Git LFS (`.gitattributes`). `.pf2` се генерират и не се commit-ват.

## Преди да се ползва

- Позициите в `theme.txt` са в пиксели за 1920×1080. На друга резолюция менюто
  няма да съвпадне с фона. Не е тествано на реален хардуер и в QEMU.
- `menu_class` разпознава ISO-тата по подниз от името на файла, с главни и
  малки букви. Ключовете са предположения за официалните имена; проверете ги
  срещу файловете, които реално са на флашката.
- Без `menu_alias` менюто показва имената на файловете. За четими имена добавете
  `menu_alias` с точните пътища до ISO-тата.
- Броят редове е фиксиран в темата: desktop и rescue по 5, server и exotic по 6.
  Повече ISO-та излизат извън фона.
