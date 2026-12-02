# CHC-COMP 2024 benchmarks

Results of the meta-interpreter of HornTest on CHC problems that do not come
from smart contracts: all the 300 problems of the LIA track (non-linear
clauses) and all the 300 problems of the LIA-Lin track (linear clauses only)
of [CHC-COMP 2024](https://github.com/chc-comp/chc-comp24-benchmarks).
Z3 is used as a reference.

Each problem is translated with `smt2map` (VeriMAP) and analyzed from the
goal `false`, with a depth bound of 400 and a timeout of 300 s; Z3 4.16.0 has
the same timeout. Run on 3 November 2026, 20 problems in parallel.

## Files

`results.csv` has one row per problem:

| column | meaning |
|---|---|
| `track` | LIA or LIA-Lin |
| `problem` | file name in the CHC-COMP repository |
| `translated` | `no` if smt2map does not translate the file |
| `z3`, `z3_time_s` | answer of Z3 (sat, unsat, unknown) and time |
| `horntest` | answer of the meta-interpreter (see below) |
| `derivations_of_false` | for unsat: derivations of false found within the timeout |
| `first_counterexample_s` | for unsat: time of the first one |
| `interpreter_tags` | raw status of the run |

The meta-interpreter answers `unsat` if it finds a derivation of false whose
constraints are satisfiable, and `sat` only if it explores all the derivations
without reaching the depth bound. Otherwise the answer is `unknown`.

`summary.py` prints the numbers of the table in the thesis:

    python3 experiments/chccomp/summary.py

| | LIA | LIA-Lin |
|---|---|---|
| Problems | 300 | 300 |
| Not translated | 5 | 19 |
| Answered by Z3 (sat / unsat) | 262 (169 / 93) | 166 (106 / 60) |
| Answered by HornTest (sat / unsat) | 69 (26 / 43) | 77 (36 / 41) |
| same answer as Z3 | 69 | 75 |
| answered only by HornTest | 0 | 2 |
| different answer from Z3 | 0 | 0 |

## How to run again

    git clone https://github.com/chc-comp/chc-comp24-benchmarks
    VERIMAP=/path/to/verimap Z3=/path/to/z3 bash experiments/chccomp/run_chccomp.sh chc-comp24-benchmarks 300 400 20

It writes `raw.csv` and one folder per problem in `run/` (about 1.5 GB).
