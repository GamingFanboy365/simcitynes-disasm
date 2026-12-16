#!/bin/sh
# Regenerates src/bankNN.s from the base ROM with da65, using
#   tools/trace/bankNN.args     tracer options, one or more per line ('#' comments;
#                               a line '# title: ...' sets the source file's title)
#   tools/trace/bankNN.entries  entry points
#   tools/trace/bankNN.names    our names and comments (optional)
# Then tools/localize_labels.py turns routine-internal branch targets into @locals,
# tools/link_names.py syncs its .export block and names its far calls, and
# tools/apply_fixups.py applies tools/trace/bankNN.fixups (optional).
# Usage: tools/reimport_bank.sh NN
# This overwrites src/bankNN.s. Banks that use each other's names may need
# two runs, with a `make` in between, so build/simcity.lbl has the names.
set -e
cd "$(dirname "$0")/.."
bank=$1
dir=tools/trace
args=$(sed -e 's/#.*//' "$dir/bank$bank.args")
title=$(sed -n 's/^# title: //p' "$dir/bank$bank.args")
base=$(echo $args | sed -n 's/.*--base \([0-9A-Fa-f]*\).*/\1/p')
names=""
[ -f "$dir/bank$bank.names" ] && names="--names $dir/bank$bank.names"
mkdir -p build
# shellcheck disable=SC2086
python3 tools/trace6502.py --quiet --bank "$bank" $args --farcall E797 --farcall E801 \
    --entries "$dir/bank$bank.entries" --known $names --info "build/b$bank.info" >/dev/null
da65 -i "build/b$bank.info" -o "build/b$bank.s"
python3 tools/import_bank.py --bank "$bank" --base "$base" --listing "build/b$bank.s" \
    --out "src/bank$bank.s" --title "$title" --export
python3 tools/localize_labels.py "src/bank$bank.s"
python3 tools/link_names.py "src/bank$bank.s"
python3 tools/apply_fixups.py "src/bank$bank.s"
