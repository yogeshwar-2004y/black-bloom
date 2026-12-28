#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
logs=$(mktemp -d /tmp/bb-other-bed.XXXXXXXX)
echo "Logs in $logs"
for rate in 30 60 120; do
  out="$logs/bed-$rate.log"
  if ! "${GODOT:-godot}" --headless --fixed-fps "$rate" --script tests/other_bed.gd --quit-after 12000 -- --archive-test >"$out" 2>&1 ||
     grep -Eq 'WARNING|ERROR| FAIL' "$out" || ! grep -q '^Bed failures 0' "$out"; then
    tail -40 "$out"
    exit 1
  fi
  echo "$rate $(grep -c ' PASS' "$out")"
done
