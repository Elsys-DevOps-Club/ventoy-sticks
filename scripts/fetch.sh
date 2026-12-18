#!/usr/bin/env bash
# Download Ventoy and the ISOs pinned in manifest.txt, verify checksums, unpack archives.
#
# Usage: scripts/fetch.sh [target...]
#   target   all | ventoy | <stick> (desktop, server, ...) | <id> (fedora, memtest, ...)
#            a stick also fetches ventoy; default is `all`
#   list     show what is pinned
#   urls     check that every pinned URL still answers, download nothing
#
# Layout (DOWNLOADS=dir overrides the default ./downloads):
#   downloads/ventoy-<ver>/   unpacked Ventoy, with Ventoy2Disk.sh
#   downloads/iso/            every ISO once
#   downloads/<stick>/        hard links: exactly the ISOs for that stick
#   downloads/cache/          archives and partial downloads
set -euo pipefail

root=$(cd "$(dirname "$0")/.." && pwd)
manifest=$root/manifest.txt
out=${DOWNLOADS:-$root/downloads}
sticks=(desktop server rescue exotic)

die() { printf 'fetch: %s\n' "$*" >&2; exit 1; }
say() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }

# id sticks name checksum url [member]
rows() { grep -vE '^[[:space:]]*(#|$)' "$manifest"; }
row()  { rows | awk -v id="$1" '$1 == id' ; }

on_stick() { # sticks-field stick
	[[ $1 == all || ,$1, == *,"$2",* ]]
}

need() { command -v "$1" >/dev/null || die "missing '$1' ($2)"; }

verify() { # file checksum
	local algo=${2%%:*} want=${2#*:} got
	[[ $algo == sha256 || $algo == sha512 ]] || die "unknown checksum type '$algo'"
	got=$("${algo}sum" "$1" | cut -d' ' -f1)
	[[ $got == "$want" ]]
}

# Download url to dst unless dst exists and matches. A stamp file remembers a
# successful check, so a second run does not hash gigabytes again.
download() { # url dst checksum
	local url=$1 dst=$2 sum=$3 stamp
	stamp=$(dirname "$dst")/.$(basename "$dst").ok
	if [[ -f $dst && -f $stamp && $stamp -nt $dst && $(<"$stamp") == "$sum" ]]; then
		return 0
	fi
	if [[ -f $dst ]] && verify "$dst" "$sum"; then
		echo "$sum" >"$stamp"; return 0
	fi
	rm -f "$dst" "$stamp"
	mkdir -p "$(dirname "$dst")"
	curl -fL --progress-bar --retry 3 --retry-delay 2 -C - -o "$dst.part" "$url" || die "download failed: $url"
	if ! verify "$dst.part" "$sum"; then
		rm -f "$dst.part"
		die "checksum mismatch for $(basename "$dst") (from $url)"
	fi
	mv "$dst.part" "$dst"
	echo "$sum" >"$stamp"
}

fetch_ventoy() {
	local id stk name sum url
	read -r id stk name sum url < <(row ventoy)
	say "$name"
	download "$url" "$out/cache/$name-linux.tar.gz" "$sum"
	if [[ ! -x $out/$name/Ventoy2Disk.sh ]]; then
		tar -xzf "$out/cache/$name-linux.tar.gz" -C "$out"
	fi
	[[ -x $out/$name/Ventoy2Disk.sh ]] || die "$name: Ventoy2Disk.sh not found after unpacking"
}

fetch_iso() { # id
	local id stk name sum url member archive
	read -r id stk name sum url member < <(row "$1")
	say "$id: $name"
	case $url in
	*.zip | *.7z)
		[[ -n $member ]] || die "$id: archive without member column"
		archive=$out/cache/$id-$(basename "${url//%2B/+}")
		download "$url" "$archive" "$sum"
		if [[ ! -f $out/iso/$name || $archive -nt $out/iso/$name ]]; then
			mkdir -p "$out/iso"
			case $url in
			*.zip) need unzip "unzip"; unzip -p "$archive" "$member" >"$out/iso/$name.part" ;;
			*.7z) need 7z "7zip / p7zip"; 7z e -so "$archive" "$member" >"$out/iso/$name.part" ;;
			esac
			[[ -s $out/iso/$name.part ]] || die "$id: '$member' not found in $(basename "$archive")"
			mv "$out/iso/$name.part" "$out/iso/$name"
		fi
		;;
	*) download "$url" "$out/iso/$name" "$sum" ;;
	esac
}

# Make downloads/<stick>/ hold exactly the stick's ISOs, as hard links into iso/.
link_sticks() {
	local s id stk name rest f
	for s in "${sticks[@]}"; do
		mkdir -p "$out/$s"
		while read -r id stk name rest; do
			if [[ $stk != - ]] && on_stick "$stk" "$s" && [[ -f $out/iso/$name ]]; then
				ln -f "$out/iso/$name" "$out/$s/$name"
			fi
		done < <(rows)
		for f in "$out/$s"/*; do
			[[ -e $f ]] || continue
			rows | awk -v n="$(basename "$f")" -v s="$s" '$3 == n && ($2 == "all" || index("," $2 ",", "," s ","))' | grep -q . || rm -f "$f"
		done
	done
}

cmd_list() {
	printf '%-11s %-25s %s\n' ID STICKS FILE
	rows | awk '{ printf "%-11s %-25s %s\n", $1, ($2 == "all" ? "all" : $2), $3 }'
}

cmd_urls() {
	local id stk name sum url rc=0
	while read -r id stk name sum url _; do
		if curl -fsL --max-time 30 -r 0-0 -o /dev/null "$url"; then
			printf 'ok    %s\n' "$id"
		else
			printf 'GONE  %s  %s\n' "$id" "$url"; rc=1
		fi
	done < <(rows)
	return $rc
}

main() {
	need curl curl; need sha256sum coreutils
	[[ $# -gt 0 ]] || set -- all
	case $1 in
	-h | --help | help) sed -n '2,/^set -e/{/^set -e/d;s/^# \{0,1\}//;p}' "$0"; exit 0 ;;
	list) cmd_list; exit 0 ;;
	urls) cmd_urls; exit ;;
	esac

	# Resolve targets into an ordered, de-duplicated list of ids.
	local t s id stk want=() seen=" "
	for t in "$@"; do
		if [[ $t == all ]]; then
			mapfile -t -O "${#want[@]}" want < <(rows | awk '{print $1}')
		elif [[ " ${sticks[*]} " == *" $t "* ]]; then
			want+=(ventoy)
			while read -r id stk _; do
				if on_stick "$stk" "$t"; then want+=("$id"); fi
			done < <(rows)
		elif [[ -n $(row "$t") ]]; then
			want+=("$t")
		else
			die "unknown target '$t' (try: scripts/fetch.sh list)"
		fi
	done

	for id in "${want[@]}"; do
		[[ $seen == *" $id "* ]] && continue
		seen+="$id "
		if [[ $id == ventoy ]]; then fetch_ventoy; else fetch_iso "$id"; fi
	done
	link_sticks
	say "done: $out"
}

main "$@"
