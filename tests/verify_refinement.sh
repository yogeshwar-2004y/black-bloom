#!/bin/sh
set -eu
: "${GODOT:?Set GODOT to the Godot executable}"
logs=$(mktemp -d /tmp/bloom-refinement.XXXXXX)
echo "Logs in $logs"
run_suite() {
	name=$1
	shift
	out="$logs/$name.txt"
	"$GODOT" --headless --log-file "$logs/$name.log" "$@" >"$out" 2>&1 || { tail "$out"; exit 1; }
	if grep -E 'ERROR:| FAIL' "$out" || ! grep -q ' PASS' "$out"; then
		tail "$out"
		exit 1
	fi
	echo "$name $(grep -c ' PASS' "$out")"
}
for fps in 30 60 120; do
	for suite in trail combat controller feedback guardian journey wood crossing travel river_journey watch chola accept expedition shipwreck mountain mountain_keys spacing poses families; do
		run_suite "$suite-$fps" --fixed-fps "$fps" --script "tests/$suite.gd" --quit-after 36000
	done
done
for mode in init complete ended retry; do
	suite=archive
	if [ "$mode" = complete ]; then suite=mountain; fi
	run_suite "save-$mode" --fixed-fps 60 --script "tests/$suite.gd" --quit-after 16000 -- --archive-test "$mode"
done
for suite in mix_check mix51 mix6 mountain_mix; do
	run_suite "$suite" --script "tests/$suite.gd"
done
