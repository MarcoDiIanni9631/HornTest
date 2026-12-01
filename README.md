# SmartHornTest

**Test generation for Solidity smart contracts from Constrained Horn Clauses (CHCs), with SWI-Prolog, CLP(Q) and Z3.**

SmartHornTest translates a Solidity contract into CHCs and explores them with a
CLP(Q)+Z3 interpreter. Every path it finds becomes a test case: concrete input
values plus the constraints on the inputs that lead to that path, written with
the Solidity names. The test cases are then turned into Foundry tests and run
on the original contract.

- **Negative test**: a path where an `assert` of the contract fails.
- **Positive test**: a path that ends without breaking any `assert`.

There are two ways to get the CHCs from the contract, called *routes*:

- **yul2chc**: Solidity is compiled to Yul by [grey](https://github.com/MarcoDiIanni9631/grey),
  then [yul-chc](https://github.com/MarcoDiIanni9631/yul-chc) translates the Yul code into CHCs.
  It analyses one function at a time.
- **SolCMC**: the CHCs are the ones written by the solc model checker
  (`--model-checker-print-query`), converted to Prolog with VeriMAP.
  It analyses every public function, one transaction after the constructor.

The interpreter is the same for both routes.

---

## Quick start with Docker (easiest)

The Docker image has all the tools already installed (SWI-Prolog, Z3, grey,
yul-chc, solc 0.8.29, VeriMAP smt2map, Foundry, ChcViz). Nothing else is needed.

```bash
docker pull ghcr.io/marcodiianni9631/smarthorntest:latest
docker tag ghcr.io/marcodiianni9631/smarthorntest:latest smarthorntest
```

From the folder that contains your contract:

```bash
docker run --rm --user $(id -u):$(id -g) -e HOME=/tmp -v "$PWD":/work smarthorntest bash /opt/smt/smarthorntest/smarthorntest_completo.sh MyContract.sol -f myFunction
```

The results are written to `MyContract_completo/` in the same folder (see below).
More examples (ChcViz graphs, the benchmark of the thesis) are in
[`docker/README.md`](docker/README.md).

## Quick start (local installation)

After the [installation](#installation):

```bash
bash smarthorntest_completo.sh path/to/MyContract.sol -f myFunction
```

This runs the whole process on one contract:

1. adds the `vgood` marker, so that positive tests are found too;
2. the yul2chc route (function `myFunction`);
3. the SolCMC route (all functions);
4. Foundry: every test case becomes a Foundry test and runs on the **original** contract;
5. `forge coverage` of the generated tests.

Everything is written to `path/to/MyContract_completo/`:

| Path | Contents |
|---|---|
| `riepilogo.txt` | what was printed on the screen: test cases, Foundry results, coverage |
| `comandi.txt` | every command that was run, in order (each line can be run again on its own) |
| `originale/` | the contract as it was given |
| `MyContract.sol` | the contract with the `vgood` marker (the one analysed) |
| `yul/`, `solcmc/` | the results of the two routes (`.zmiout`, `.test_cases.json`, ...) |
| `foundry_yul/`, `foundry_solcmc/` | Foundry projects: `test/*.t.sol` and `forge.json` (the output of `forge test --json`) |
| `coverage_yul.txt`, `coverage_solcmc.txt` | the output of `forge coverage` |

Options (all optional):

| Option | Meaning |
|---|---|
| `-f NAME` | function to analyse on the yul2chc route (default: the first one) |
| `-t SEC` | interpreter timeout |
| `-d N` | maxdepth (maximum number of resolution steps) |
| `-s yul` or `-s solcmc` | run only one route |
| `-n` | no `vgood` marker: negative tests only |

The default timeout and maxdepth are read from `smarthorntest.conf`.
`bash smarthorntest_completo.sh -h` prints the help.

### Reading the results

- A **negative** test is *confirmed* when Foundry stops with
  `panic: assertion failed (0x01)`: the assert really fails with those values.
- A **positive** test is *confirmed* when the call passes without errors.
- Foundry only runs the generated tests. It does not verify the contract: a
  confirmed test tells that the test does what it claims, nothing more.
- Paths that revert before reaching any assert (for example a `require` that
  fails) do not become tests. Their branches stay uncovered in `forge coverage`.

---

## Installation

Not needed if you use the [Docker image](#quick-start-with-docker-easiest).

**1. Clone this repo**
```bash
git clone --depth 1 https://github.com/MarcoDiIanni9631/SmartHornTest.git smarthorntest
cd smarthorntest
```

**2. Run the install script**
```bash
bash script/install.sh
```
It clones `grey`, `yul-chc`, `swi-prolog-z3` and `forge-std` next to this
repo, gets a ready-to-use Z3 build and compiles the SWI-Prolog/Z3 bridge.
It does not install system packages (no `sudo`). At the end it prints
`BRIDGE OK`, then checks the tools it does not install and says what is
missing and which part of the pipeline needs it.

**3. Try it on a contract**
```bash
bash smarthorntest_completo.sh path/to/MyContract.sol -f myFunction
```

Requirements, problems during the installation and how the paths work:
[`docs/INSTALL.md`](docs/INSTALL.md).

---

## More documentation

- [`docs/INSTALL.md`](docs/INSTALL.md): requirements and installation details
- [`docs/DETAILS.md`](docs/DETAILS.md): the two routes, the `vgood` marker, the output files, the format of `.test_cases.json`
- [`docs/COMMANDS.md`](docs/COMMANDS.md): every step on its own, to try or debug
- [`docker/README.md`](docker/README.md): more Docker examples; [`docker/VALIDATION.md`](docker/VALIDATION.md): Docker gives the same results as the thesis

---

## Acknowledgments

This project is partially supported by the PNRR project FAIR (Future AI Research, PE00000013),
Spoke 9 (Green-aware AI), under the NRRP MUR program funded by the NextGenerationEU.
