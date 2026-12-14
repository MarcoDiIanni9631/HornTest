#!/bin/bash
# step4_constr.sh <contract.t.pl>
# Riscrive le operazioni aritmetiche in forma constr(). Produce ContractName.t_constr.pl.
#
# Esempio:
#   bash script/step4_constr.sh test/MyContract/MyContract.t.pl

set -euo pipefail

SCRIPT_DIR="$(dirname "$(readlink -f "$0")")"

[ $# -lt 1 ] && { echo "Usage: $0 <contract.t.pl>"; exit 1; }

TPL="$(readlink -f "$1")"
BASE="$(basename "$TPL" .t.pl)"

echo "=== STEP 4: constr → $BASE.t_constr.pl ==="
python3 "$SCRIPT_DIR/yulPl2Constr.py" "$TPL"
# type ranges of the parameters (needs .sol and .aux.pl next to the .t.pl)
DIR="$(dirname "$TPL")"
if [ -f "$DIR/$BASE.sol" ] && [ -f "$DIR/$BASE.aux.pl" ]; then
  python3 "$SCRIPT_DIR/add_type_ranges.py" "$DIR/$BASE.t_constr.pl"
fi
echo "[OK] $BASE.t_constr.pl generated"
