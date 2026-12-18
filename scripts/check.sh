#!/usr/bin/env bash
# Consistency checks between manifest.txt, sticks/*/ventoy.json, themes and README.
# Offline; run by `make check`.
set -euo pipefail

root=$(cd "$(dirname "$0")/.." && pwd)
cd "$root"
rc=0
fail() { printf 'check: %s\n' "$*" >&2; rc=1; }
rows() { grep -vE '^[[:space:]]*(#|$)' manifest.txt; }

command -v jq >/dev/null || { echo "check: missing 'jq'" >&2; exit 1; }

# Every row is well-formed.
while read -r id stk name sum url member extra; do
	[[ -z $extra ]] || fail "$id: too many columns"
	[[ $sum =~ ^(sha256:[0-9a-f]{64}|sha512:[0-9a-f]{128})$ ]] || fail "$id: bad checksum '$sum'"
	[[ $url == https://* ]] || fail "$id: url is not https"
	case $url in *.zip | *.7z) [[ -n $member ]] || fail "$id: archive needs a member column" ;; esac
done < <(rows)
dups=$(rows | awk '{print $1}' | sort | uniq -d)
[[ -z $dups ]] || fail "duplicate ids: $dups"

for dir in sticks/*/; do
	s=$(basename "$dir")
	json=sticks/$s/ventoy.json theme=themes/$s/theme.txt
	jq empty "$json" || { fail "$json: invalid JSON"; continue; }
	[[ -f $theme ]] || fail "$s: no $theme"

	mapfile -t keys < <(jq -r '.menu_class[].key' "$json")
	mapfile -t isos < <(rows | awk -v s="$s" '$2 == "all" || index("," $2 ",", "," s ",") {print $3}')

	# Each ISO gets an icon, and no key is left without an ISO.
	for iso in "${isos[@]}"; do
		hit=0
		for k in "${keys[@]}"; do if [[ $iso == *"$k"* ]]; then hit=1; fi; done
		((hit)) || fail "$s: $iso matches no menu_class key"
	done
	for k in "${keys[@]}"; do
		hit=0
		for iso in "${isos[@]}"; do if [[ $iso == *"$k"* ]]; then hit=1; fi; done
		((hit)) || fail "$s: menu_class key '$k' matches no ISO in manifest.txt"
	done

	# The menu has a fixed number of rows drawn into background.png.
	fits=$(awk '$1=="height"{h=$3} $1=="item_height"{i=$3} $1=="item_spacing"{p=$3} END{print int((h+p)/(i+p))}' "$theme")
	((${#isos[@]} <= fits)) || fail "$s: ${#isos[@]} ISOs, the theme has room for $fits"
done

# README badge and guide name the pinned Ventoy version.
ver=$(rows | awk '$1 == "ventoy" {sub(/^ventoy-/, "", $3); print $3}')
grep -q "badge/Ventoy-$ver-" README.md || fail "README badge is not Ventoy $ver"
stale=$(grep -oE 'ventoy-[0-9]+\.[0-9]+\.[0-9]+' README.md | grep -vx "ventoy-$ver" | sort -u || true)
[[ -z $stale ]] || fail "README mentions other Ventoy versions: $stale"

((rc == 0)) && echo "check: ok"
exit $rc
