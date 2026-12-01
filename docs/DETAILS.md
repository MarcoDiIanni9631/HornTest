# How SmartHornTest works

## The two routes

```
                    Solidity contract (.sol)
                              │
                 add_vgood.py (positive tests)
                              │
         ┌────────────────────┴────────────────────┐
         │ yul2chc                                 │ SolCMC
         │ grey: .sol -> Yul (.json)               │ solc --model-checker-print-query (.smt2)
         │ yul-chc: Yul -> CHCs (.pl)              │ solcmc_assume_asserts.py
         │ transform (.t.pl)                       │ VeriMAP smt2map (.smt2.pl)
         │ yulPl2Constr.py (.t_constr.pl)          │ smt2pl_to_constr.pl --single-tx (.chc.pl)
         └────────────────────┬────────────────────┘
                              │
            InterpreterAnalysis5.2.sh: CLP(Q)+Z3 interpreter
            (target incorrect for yul2chc, ff for SolCMC)
                              │
                           .zmiout
                              │
         zmiout2json.py (yul2chc) / solcmc_zmiout2json.py (SolCMC)
                              │
                     .test_cases.json
                              │
            witnesses2foundry.py -> forge test, forge coverage
```

The `.zmiout` file name tells the outcome: `derivable` means that at least one
test was found, `nonDerivable` that no path reaches the target within the
given maxdepth and timeout.

### The `vgood` marker

`script/add_vgood.py` adds `uint256 vgood = 42;` at the start of every function
and `vgood = 1042; assert(vgood < 20);` before every `return` and at the end.
That assert fails exactly on the paths that pass every real assert, so the
interpreter finds those paths too. A test whose model holds the value 1042 is
positive; the others are negative. The Foundry tests always run on the
contract without the marker.

---

## The yul2chc route alone: `sol2analysis.sh`

```bash
nohup bash script/sol2analysis.sh --gen-aux --aux-hint _myFunction_ \
  --maxdepth 100 --timeout 600 --varz3 --varclpq \
  path/to/MyContract/MyContract.sol incorrect &
```

All output files are written to the same folder as the `.sol`.
`--gen-aux` writes the entry point (`.aux.pl`) automatically; `--aux-hint`
picks the function when the contract has more than one.

| Flag | Meaning |
|---|---|
| `--until-tpl` | stop after the conversion (no analysis) |
| `--skip-convert` | skip the conversion (use the existing `.t_constr.pl`) |
| `--gen-aux` | write the `.aux.pl` entry point automatically |
| `--aux-hint NAME` | function to analyse, used by `--gen-aux` |
| `--timeout SEC` | interpreter timeout in seconds |
| `--maxdepth N` | maximum number of resolution steps |
| `--varz3` | write `.vars_z3.txt` with the constraints projected by Z3 |
| `--varclpq` | write `.vars_clpq.txt` with the constraints projected by CLP(Q) |
| `--annotate` | write `.annotated.sol` with the constraints as a comment |
| `--graph` | draw the CHC dependency graph in SVG (needs CHCViz) |
| `--highlight` | highlight the path of each test on the CHC graph (implies `--graph`) |
| `--skip-existing` | skip the analysis if a `.zmiout` already exists |

`smarthorntest.sh` is a shorter launcher for the same route: it reads its
defaults from `smarthorntest.conf` and runs in the background
(`bash smarthorntest.sh -h` for the help).

### Output files of the yul2chc route

| File | Produced by | Contents |
|---|---|---|
| `Contract.json` | grey | Yul intermediate representation |
| `Contract.pl` | yul-chc | raw CHC clauses |
| `Contract.aux.pl` | sol2tpl.py | function entry point |
| `Contract.t.pl` | transform | transformed CHC clauses |
| `Contract.t.pl-defs.txt` | transform | predicate definitions (needed by the vars scripts) |
| `Contract.t_constr.pl` | yulPl2Constr.py | CHC clauses with CLP(Q) constraints |
| `Contract.t_constr.pl.*.zmiout` | InterpreterAnalysis5.2.sh | analysis output |
| `...zmiout.vars_z3.txt` | zmiout2vars_z3.py | test values and projected constraints (Z3) |
| `...zmiout.vars_clpq.txt` | zmiout2vars_clpq.py | test values and projected constraints (CLP(Q)) |
| `Contract.test_cases.json` | zmiout2json.py | test cases (see below) |
| `Contract.annotated.sol` | annotate_sol.py | original `.sol` with the constraints as a comment |
| `dot_dias/*.svg` | chcviz | CHC dependency graph |
| `dot_dias/*_testN_<kind>_highlighted.{dot.svg,html}` | zmiout2dot_highlight.py / dot2html.py | CHC graph with the path of test N highlighted |
| `dot_dias/*_alltests_index.html` | step9_highlight.sh | index of all the highlighted graphs |
| `dot_dias/sol_cfg/*.html` | step10_sol_cfg.sh | Solidity CFG per function (via Slither), linked to the CHC graph |

The SolCMC route writes `Contract.smt2`, `Contract.smt2.pl`, `Contract.chc.pl`,
the `.zmiout` and `Contract.test_cases.json`. Its single steps are in
[`docs/COMMANDS.md`](COMMANDS.md).

---

## The test cases: `.test_cases.json`

Both routes write the same format. This is the first test of the
`Bonus` example (`addBonus(uint256 points)`, yul2chc route):

```json
{
  "contractName": "Bonus",
  "stateVariables": [],
  "functions": [{
    "signature": "addBonus(uint256)",
    "params": ["points"],
    "test_cases": [{
      "id": 1,
      "kind": "positive",
      "concrete_values": ["points == 11"],
      "constraints_z3": ["points >= 11"],
      "constraints_clpq": ["points>10"],
      "constraints_z3_start": ["points >= 11"],
      "constraints_clpq_start": ["points>10"]
    }]
  }]
}
```

- `kind`: `negative` (an assert fails) or `positive` (no assert fails).
- `concrete_values`: the values chosen by Z3 for the parameters and the state variables.
- `constraints_z3`, `constraints_clpq`: the constraints of the path, projected
  on the Solidity names by Z3 (quantifier elimination) and by CLP(Q) (`dump/3`).
  The state variables are taken where the path ends.
- `constraints_z3_start`, `constraints_clpq_start`: the same, with the state
  variables taken when the call starts.
- The SolCMC route also writes `error_code` (the error number of solc) and
  `failed_assert` (the condition of the failed assert, when it is known).
