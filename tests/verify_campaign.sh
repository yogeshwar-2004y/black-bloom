#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
export BB_ROUTE_DIR="$(mktemp -d /tmp/bb-route.XXXXXXXX)"
echo "Logs in $BB_ROUTE_DIR"
run_suite() {
  suite=$1
  fps=$2
  shift 2
  log="$BB_ROUTE_DIR/$suite-$fps.log"
  if ! "${GODOT:-godot}" --headless --fixed-fps "$fps" --script "tests/$suite.gd" --quit-after 36000 -- "$@" >"$log" 2>&1 || grep -Eq 'ERROR|WARNING| FAIL' "$log" || ! grep -q ' PASS' "$log"; then
    tail -30 "$log"
    exit 1
  fi
  echo "$suite-$fps $(grep -c ' PASS' "$log")"
}
for rate in 30 60 120; do
  run_suite campaign "$rate" --archive-test
  run_suite quality61b "$rate"
done
for part in crossing chola expedition mountain; do
  run_suite "$part" 60 --campaign-route
done
grep 'Resume at dawn PASS' "$BB_ROUTE_DIR/mountain-60.log"
