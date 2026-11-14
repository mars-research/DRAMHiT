#!/usr/bin/env bash
# asm_study measurement: run_stream (bwgap protocol) over a25 workloads + ports + PEBS profiles.
#   ./run_measure.sh <out-tag> <variant-dir-name>...       e.g. ./run_measure.sh T1 S_base S_idx ...
# FILLS (default "10 50 90"), REPS (default 3), PORT_REPS (default 2) via env.
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"; cd "$HERE/../bwgap"
TAG=$1; shift
FILLS=${FILLS:-10 50 90}; REPS=${REPS:-3}; PORT_REPS=${PORT_REPS:-2}
W=(); for v in "$@"; do for f in $FILLS; do W+=("a25_${v}_f$f"); done; done
P=(); for v in "$@"; do P+=("a25_${v}_f10"); done
python3 run_stream.py --reserve --reps "$REPS" --interval-ms 100 --workloads "${W[@]}" --out "asm_$TAG"
for s in ports_a td; do
  python3 run_stream.py --reps "$PORT_REPS" --interval-ms 100 --workloads "${P[@]}" --core-set $s --out "asm_${TAG}_$s"
done
for v in "$@"; do python3 "$HERE/profile.py" "$HERE/builds/$v"; done
echo MEASURE_DONE
