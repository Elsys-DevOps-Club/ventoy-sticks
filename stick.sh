#!/bin/sh
set -eu
cd "$(dirname "$0")"

die() { echo "stick: $*" >&2; exit 1; }
names() { sed -n 's/.*<file name="\([^"]*\)".*/\1/p' "metalink/$1.meta4"; }
iso() { case $1 in *.zip) echo "downloads/${1%.*}" ;; *) echo "downloads/$1" ;; esac; }

dry= dest= disk= sticks=
for a; do
	if [ "$a" = --dry-run ]; then
		dry=--dry-run
	elif [ -f "sticks/$a.json" ]; then
		sticks="$sticks $a"
	elif [ -z "$dest$disk" ] && [ -b "$a" ]; then
		disk=$a
	elif [ -z "$dest$disk" ] && [ -d "$a" ]; then
		dest=$a
	else
		die "'$a' is neither a stick (sticks/*.json), a disk (/dev/sdX) nor a directory"
	fi
done
if [ -z "$sticks" ]; then
	[ -z "$dest$disk" ] || die "name the stick to put on $dest$disk"
	for f in sticks/*.json; do sticks="$sticks $(basename "$f" .json)"; done
fi
[ -z "$dest$disk" ] || [ "$(echo $sticks | wc -w)" -eq 1 ] || die "one stick at a time"

if [ -n "$disk" ]; then
	[ "$(lsblk -dno TYPE "$disk")" = disk ] || die "$disk is a partition; give the whole disk, e.g. /dev/sdb"
	[ "$(lsblk -dbno SIZE "$disk")" -gt 0 ] || die "$disk is empty (no medium)"
	if lsblk -lno MOUNTPOINTS "$disk" | grep -qxE '/|/boot(/efi)?|/home|/usr|/var|\[SWAP\]'; then
		die "$disk holds this system's own filesystems"
	fi
	command -v parted >/dev/null || PATH=$PATH:/usr/sbin:/sbin
	command -v parted >/dev/null || die "parted not found (package parted)"
fi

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
		esac
		[ -s "$i.part" ] || die "${i##*/} not found in $a"
		mv "$i.part" "$i"
	done
done

if [ -z "$dest$disk" ]; then
	echo
	echo "Make a stick:  ./stick.sh <stick> /dev/sdX"
	exit 0
fi

part() { lsblk -lnpo NAME,LABEL "$disk" | awk -v l="$1" '$2 == l { print $1; exit }'; }
mounted=
if [ -n "$disk" ]; then
	if [ -z "$(part VTOYEFI)" ]; then
		echo
		lsblk -dno NAME,SIZE,TRAN,MODEL "$disk"
		echo "Ventoy will be installed on $disk. Everything on it is erased."
		sudo sh "$ventoy/Ventoy2Disk.sh" -i -g "$disk" || die "Ventoy was not installed"
		command -v udevadm >/dev/null && udevadm settle
		sleep 2
	fi
	p=$(part Ventoy)
	[ -n "$p" ] || die "no partition labelled Ventoy on $disk"
	dest=$(findmnt -nro TARGET -S "$p" | head -n 1)
	if [ -z "$dest" ]; then
		if command -v udisksctl >/dev/null && udisksctl mount -b "$p" >/dev/null 2>&1; then
			mounted=udisksctl
		else
			dest=$(mktemp -d)
			sudo mount -o "uid=$(id -u),gid=$(id -g)" "$p" "$dest"
			mounted=sudo
		fi
		[ -n "$dest" ] || dest=$(findmnt -nro TARGET -S "$p" | head -n 1)
	fi
fi

s=${sticks# }
echo "copy $s -> $dest"
mkdir -p "$dest/ventoy/theme"
cp "sticks/$s.json" "$dest/ventoy/ventoy.json"
rm -rf "$dest/ventoy/theme/fonts" "$dest/ventoy/theme/$s"
cp -R ventoy/theme/fonts "ventoy/theme/$s" "$dest/ventoy/theme/"
for x in common "$s"; do
	for n in $(names "$x"); do
		f=$(iso "$n") b=$(basename "$(iso "$n")")
		if [ -f "$dest/$b" ] && [ "$(wc -c <"$dest/$b")" -eq "$(wc -c <"$f")" ]; then
			echo "  $b (already there)"
			continue
		fi
		echo "  $b"
		cp "$f" "$dest/"
	done
done
echo "writing to the stick..."
sync
case $mounted in
udisksctl) udisksctl unmount -b "$p" >/dev/null ;;
sudo) sudo umount "$dest" && rmdir "$dest" ;;
esac
echo "done"
