#!/bin/bash
# CHC-COMP 2024 benchmarks (LIA and LIA-Lin) on the meta-interpreter of HornTest,
# with Z3 as reference.
# Route: smt2map (VeriMAP) -> meta-interpreter (goal ff), no converter in between.
# Usage: run_chccomp.sh BENCH_DIR [TIMEOUT_SEC] [MAXDEPTH] [PARALLEL]
#   BENCH_DIR: a copy of https://github.com/chc-comp/chc-comp24-benchmarks
#              (the folders LIA/ and LIA-Lin/ are used)
#   env: VERIMAP (VeriMAP folder with scripts/smt2map), Z3 (z3 binary)
# Output: one folder per problem in run/TRACK/NAME/ and raw.csv with
#   track,name,smt2map_ok,z3,z3_time,ours,interp_tags,tests,first_cex_time
# ours: unsat = derivation of ff found (counterexample); sat = whole tree explored,
# no ff and depth bound never reached; unknown = otherwise (timeout or depth bound).
set -u
B=$(cd "$1" && pwd)
T=${2:-300}; D=${3:-400}; P=${4:-20}
E=$(cd "$(dirname "$0")" && pwd)
R=$(cd "$E/../.." && pwd)
VERIMAP=${VERIMAP:-$R/../verimap}
Z3=${Z3:-z3}
one() {
  f=$1; E=$2; R=$3; VERIMAP=$4; Z3=$5; T=$6; D=$7
  cat=$(basename "$(dirname "$f")"); n=$(basename "$f" .smt2)
  d="$E/run/$cat/$n"; mkdir -p "$d"; cp "$f" "$d/$n.smt2"
  # Z3, same timeout, 16 GB memory limit
  s=$(date +%s.%N)
  z=$( (ulimit -v 16000000; timeout "$T" "$Z3" "$d/$n.smt2") 2>&1 | head -1 )
  zt=$(awk -v a="$s" -v b="$(date +%s.%N)" 'BEGIN{printf "%.1f", b-a}')
  case "$z" in sat|unsat) ;; *) z=unknown ;; esac
  # translation with smt2map
  (cd "$VERIMAP" && timeout 300 ./scripts/smt2map "$d/$n.smt2" > "$d/smt2map.log" 2>&1)
  sm=0; [ -s "$d/$n.smt2.pl" ] && grep -q '^ff' "$d/$n.smt2.pl" && sm=1
  ours=; tags=; nt=0; fc=
  if [ $sm = 1 ]; then
    s=$(date +%s.%N)
    (cd "$R/script" && bash InterpreterAnalysis5.2.sh --timeout "$T" --maxdepth "$D" "$d/$n.smt2.pl" ff) > "$d/run.log" 2>&1 &
    pid=$!
    # time of the first counterexample
    while kill -0 $pid 2>/dev/null; do
      if [ -z "$fc" ] && grep -qs "FF FOUND" "$d"/*.tmpout; then fc=$(awk -v a="$s" -v b="$(date +%s.%N)" 'BEGIN{printf "%.1f", b-a}'); fi
      sleep 1
    done
    zm=$(ls "$d"/*.zmiout 2>/dev/null | head -1)
    if [ -n "$zm" ]; then
      tags=$(basename "$zm" | sed "s/^$n\.smt2\.pl\.//; s/\.zmiout$//")
      nt=$(grep -c "TEST #" "$zm")
      [ -z "$fc" ] && [ "$nt" -gt 0 ] && fc=$(awk -v a="$s" -v b="$(date +%s.%N)" 'BEGIN{printf "%.1f", b-a}')
      case "$tags" in
        *.derivable.*) ours=unsat ;;
        *nonDerivable*MaxDepthNotReached*totalExplored*) ours=sat ;;
        *) ours=unknown ;;
      esac
    else ours=error; fi
  fi
  echo "$cat,$n,$sm,$z,$zt,$ours,$tags,$nt,$fc"
}
export -f one
echo "Start $(date '+%F %T'): timeout ${T}s, depth bound $D, $P in parallel"
echo "track,name,smt2map_ok,z3,z3_time,ours,interp_tags,tests,first_cex_time" > "$E/raw.csv"
ls "$B"/LIA-Lin/*.smt2 "$B"/LIA/*.smt2 | xargs -P "$P" -I{} bash -c 'one "$@" >> "$2/raw.csv"' _ {} "$E" "$R" "$VERIMAP" "$Z3" "$T" "$D"
echo "End $(date '+%F %T')"
