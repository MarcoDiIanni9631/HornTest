# Installation details

Not needed if you use the [Docker image](../README.md#quick-start-with-docker-easiest).

## Steps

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

## Requirements

Installed by `script/install.sh`:

| Tool | Notes |
|---|---|
| [grey](https://github.com/MarcoDiIanni9631/grey) | Solidity to Yul (bundles its own `solc`) |
| [yul-chc](https://github.com/MarcoDiIanni9631/yul-chc) | Yul to CHCs, plus the transformer |
| [swi-prolog-z3](https://github.com/MarcoDiIanni9631/swi-prolog-z3) | SWI-Prolog / Z3 bridge (compiled by the script) |
| [Z3](https://github.com/Z3Prover/z3) 4.15 | SMT solver (prebuilt release) |
| [forge-std](https://github.com/foundry-rs/forge-std) | standard library for the Foundry tests |

Needed before running the script:

| Tool | Needed for |
|---|---|
| [SWI-Prolog](https://www.swi-prolog.org/Download.html) 9.2+ (`swipl`, `swipl-ld`) | the interpreter |
| Python 3.8+ with `z3-solver` (`pip install z3-solver`) | the pipeline scripts and the projected constraints |
| `git`, `gcc`, `unzip`, `rsync`, `curl` or `wget` | the installation |
| [solc](https://github.com/ethereum/solidity/releases) on the `PATH` | the SolCMC route |
| VeriMAP (`scripts/smt2map`), in `../verimap` or in `$VERIMAP` | the SolCMC route |
| [Foundry](https://getfoundry.sh) (`forge`) | the Foundry tests and the coverage |
| [CHCViz](https://github.com/MarcoDiIanni9631/CHCViz) as `chcviz` on the `PATH` | only the CHC graph (`--graph`, `--highlight`) |
| [Slither](https://github.com/crytic/slither) | only the Solidity CFG (`step10_sol_cfg.sh`) |

> **Note:** `grey` and `yul-chc` above point to forks, not the original
> `costa-group/grey` and `chc-lab/yul-chc`. The public versions of these two
> projects do not work together out of the box (the JSON that `grey` produces
> and the JSON that `yul-chc` expects do not match, and `yul-chc` is missing
> one file). The forks fix both problems and are the versions this pipeline
> is tested against.

## If something goes wrong

If `swipl` is installed but not on your `PATH` (for example, you built it
from source into a custom folder), set `SWIPL_BIN` before running the script:
```bash
export SWIPL_BIN=/path/to/your/swipl
bash script/install.sh
```

The default Z3 download is built for Linux x86_64 with glibc 2.39 or newer.
On an older system the script uses the Z3 library of the `z3-solver` Python
package instead (so install `z3-solver` first). On a machine that is not
Linux x86_64, get the right build from the
[Z3 releases page](https://github.com/Z3Prover/z3/releases) and point the script at it:
```bash
ARCHIVE_URL=https://github.com/Z3Prover/z3/releases/download/z3-4.15.2/<your-build>.zip bash script/install.sh
```
Or, if you already have Z3 installed somewhere (for example built from source), skip the download:
```bash
SKIP_Z3=1 Z3_INCLUDE=/path/to/z3/include Z3_LIB_DIR=/path/to/z3/lib bash script/install.sh
```

## How the paths work (`script/config.sh`)

Every pipeline script reads its paths from `script/config.sh`. By default it
assumes this layout, which is the one `script/install.sh` sets up:

```
<parent folder>/
  smarthorntest/               <- this repo
  grey/
  yul-chc/
  swi-prolog-z3/
  z3/
  forge-std/
  verimap/                     <- only for the SolCMC route, not cloned by install.sh
```

You can override any of these with an environment variable, without touching any file:

```bash
export GREY_DIR=/somewhere/else/grey
export YULCHC_DIR=/somewhere/else/yul-chc
export SWIZ3_TURIBE_PATH=/somewhere/else/swi-prolog-z3
export SWIPL_BIN=/somewhere/else/swipl
export Z3_LIB_DIR=/somewhere/else/z3/lib
export FORGE_STD=/somewhere/else/forge-std
export VERIMAP=/somewhere/else/verimap
```
