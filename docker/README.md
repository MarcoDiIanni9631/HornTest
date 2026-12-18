# HornTest in Docker

One image with all the tools of the thesis pipeline:

| Tool | Version | Used for |
|---|---|---|
| SWI-Prolog | 9.3.32 (thesis: 9.3.31, not available as an amd64 image) | meta-interpreter |
| Z3 | 4.15.3 (z3-solver) | meta-interpreter, projected constraints |
| swi-prolog-z3 bridge | fork | meta-interpreter |
| grey (+ bundled solc with `--yul-cfg-json`) | fork | yul2chc route |
| yul-chc | fork, branch `thesis` | yul2chc route |
| solc | 0.8.29 | SolCMC route |
| Foundry (forge) | 1.0.0 | Foundry tests, coverage |
| CHCViz, Graphviz, Logtalk 3.77 | | CHC graph (Chapter 7) |
| Slither | 0.11.6 | Solidity control-flow graph (Chapter 7) |
| smt2map | VeriMAP | SolCMC route (SMT-LIB CHCs to Prolog clauses) |

smt2map needs the VeriMAP transformer files, which are taken from yul-chc,
plus `src/smt2map.pl` (VeriMAP, included with the permission of its authors)
and `src/smtlib2_parser.pl` (HHU Duesseldorf, EPL 1.0), in `verimap_smt2map/`.

## Get the image

Ready-made image, built by GitHub Actions from this folder:

    docker pull ghcr.io/marcodiianni9631/horntest:latest
    docker tag ghcr.io/marcodiianni9631/horntest:latest horntest

Or build it yourself (about 10 minutes):

    docker build -t horntest .

## Use

Run from the folder that contains your contract (it is mounted as `/work`):

    docker run --rm --user $(id -u):$(id -g) -e HOME=/tmp -v "$PWD":/work horntest bash /opt/smt/smarthorntest/smarthorntest_completo.sh MyContract.sol -f myFunction

Without `-s yul` both routes run (yul2chc and SolCMC).

CHC graph with the paths of the tests, and the Solidity control-flow graph
(after the run above):

    docker run --rm --user $(id -u):$(id -g) -e HOME=/tmp -v "$PWD":/work horntest bash -c 'cd /opt/smt/smarthorntest && bash script/step7_graph.sh /work/MyContract_completo/yul/MyContract/MyContract.t.pl && bash script/step9_highlight.sh --all-tests /work/MyContract_completo/yul/MyContract/MyContract.t.pl && bash script/step10_sol_cfg.sh /work/MyContract_completo/yul/MyContract/MyContract.sol'

Open `MyContract_completo/yul/MyContract/dot_dias/MyContract_alltests_index.html` in a browser.

For the SolCMC route, `--highlight` builds the graph and one page per test in
the same run:

    docker run --rm --user $(id -u):$(id -g) -e HOME=/tmp -v "$PWD":/work horntest bash /opt/smt/smarthorntest/script/solcmc_route.sh /work/MyContract.sol --highlight --timeout 600 --maxdepth 100

The pages are in `solcmc/MyContract/dot_dias/` (index: `MyContract_alltests_index.html`).

Benchmark of the thesis (all of it takes several hours; a filter selects a part):

    docker run --rm --user $(id -u):$(id -g) -e HOME=/tmp -v "$PWD":/work horntest bash /opt/smt/smarthorntest/experiments/run_all.sh /work/rerun soltg/sanity

Without the filter it runs all the 206 contracts (several hours). The results
depend on the timeout of 600 s, so on a slower machine a few contracts may
reach the timeout where the thesis did not.

## Online demo

`demo/` adds a small web page on top of the image (for example for Hugging
Face Spaces, port 7860). Paste a contract, choose the function, and the page
shows the test cases of both routes, the Foundry results and the ChcViz graphs.
One analysis at a time, 300 s per route.

    docker build -t horntest-demo demo/
    docker run --rm -p 7860:7860 horntest-demo

then open http://localhost:7860.
