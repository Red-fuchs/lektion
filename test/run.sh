#!/usr/bin/env bash
set -e; L=$(cd "$(dirname "$0")/.." && pwd)/bin/lektion
for be in plain $(command -v mem >/dev/null && echo mem); do
  export LEKTION_BACKEND=$be LEKTION_DIR=$(mktemp -d)
  $L harvest 'noise
LEKTION: Approve auf frischen Vorschlag wird abgelehnt -> erst Notiz posten
LEKTION: Zitate immer mit Seitenangabe -> sonst unbelegt'
  $L add "LEKTION: Zitate immer mit Seitenangabe -> sonst unbelegt"   # dedupe (plain)
  out=$($L get "Vorschlag Approve" 1); grep -q Approve <<<"$out" || { echo "FAIL get $be"; exit 1; }
  [[ -z $($L get "xyzzy" 1) || $be == mem ]] || { echo "FAIL empty $be"; exit 1; }
  $L block "Seitenangabe" | grep -q '^Learned' || { echo "FAIL block $be"; exit 1; }
  [[ $be == plain ]] && [[ $($L ls | wc -l) -eq 2 ]] || [[ $be == mem ]] || { echo "FAIL dedupe"; exit 1; }
  echo "ok $be"
done
