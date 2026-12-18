#!/bin/sh
set -eu
cd "$(dirname "$0")"

die() { echo "stick: $*" >&2; exit 1; }
names() { sed -n 's/.*<file name="\([^"]*\)".*/\1/p' "metalink/$1.meta4"; }
iso() { case $1 in *.zip | *.7z) echo "downloads/${1%.*}" ;; *) echo "downloads/$1" ;; esac; }

dry= dest= sticks=
for a; do
	if [ "$a" = --dry-run ]; then
		dry=--dry-run
	elif [ -f "sticks/$a.json" ]; then
		sticks="$sticks $a"
	elif [ -d "$a" ]; then
		[ -z "$dest" ] || die "two destinations: $dest and $a"
		dest=$a
	else
		die "'$a' is neither a stick (sticks/*.json) nor a directory"
	fi
done
if [ -z "$sticks" ]; then
	[ -z "$dest" ] || die "name the stick to copy to $dest"
	for f in sticks/*.json; do sticks="$sticks $(basename "$f" .json)"; done
fi
[ -z "$dest" ] || [ "$(echo $sticks | wc -w)" -eq 1 ] || die "copy one stick at a time"

command -v aria2c >/dev/null || die "aria2c not found (package aria2)"
lists="metalink/ventoy-linux.meta4 metalink/common.meta4"
for s in $sticks; do lists="$lists metalink/$s.meta4"; done
aria2c --conf-path=aria2.conf $dry $lists || die "aria2c failed, see the table above"
[ -z "$dry" ] || exit 0

v=$(names ventoy-linux)
ventoy=downloads/${v%-linux.tar.gz}
[ -x "$ventoy/Ventoy2Disk.sh" ] || tar -xzf "downloads/$v" -C downloads

for s in common $sticks; do
	for n in $(names "$s"); do
		a=downloads/$n i=$(iso "$n")
		[ "$a" != "$i" ] || continue
		if [ -f "$i" ] && [ "$i" -nt "$a" ]; then continue; fi
		echo "unpack $i"
		case $a in
		*.zip) command -v unzip >/dev/null || die "unzip not found"
			unzip -p "$a" "${i##*/}" >"$i.part" ;;
		*.7z) command -v 7z >/dev/null || die "7z not found (package 7zip or p7zip)"
			7z e -so "$a" "${i##*/}" >"$i.part" ;;
		esac
		[ -s "$i.part" ] || die "${i##*/} not found in $a"
		mv "$i.part" "$i"
	done
done

if [ -z "$dest" ]; then
	echo
	echo "Ventoy:        $ventoy/Ventoy2Disk.sh"
	echo "Copy a stick:  ./stick.sh <stick> /path/to/Ventoy"
	exit 0
fi

s=${sticks# }
echo "copy $s -> $dest"
mkdir -p "$dest/ventoy/theme"
cp "sticks/$s.json" "$dest/ventoy/ventoy.json"
cp -R ventoy/theme/fonts "ventoy/theme/$s" "$dest/ventoy/theme/"
for x in common "$s"; do
	for n in $(names "$x"); do
		echo "  $(basename "$(iso "$n")")"
		cp "$(iso "$n")" "$dest/"
	done
done
sync
echo "done"
