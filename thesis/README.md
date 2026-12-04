# Thesis material

This folder holds the original files behind the tables, figures and appendices
of the PhD thesis that are not already elsewhere in this repository. The table
below says, for each item of the thesis, where its data comes from.

| Thesis item | Original files |
|---|---|
| Table 5.1, Figure 5.5 (running example `RewardSystem`) | `RewardSystem_run/` (HornTest Docker run, both routes: `yul/`, `solcmc/`, Foundry projects `foundry_yul/`, `foundry_solcmc/`, commands in `comandi.txt`) |
| Listing 5.4 (meta-interpreter, simplified) | `../src/core/main.pl` |
| Table 5.2 (CHC-COMP) | `../experiments/chccomp/` |
| Figures 5.6, 5.7, 5.8 (evaluation charts) | `ch5_charts/riepilogo.csv` |
| Appendix B (results of every contract) | `../experiments/summary.csv`, `../experiments/foundry.csv` and the per-contract folders of `../experiments/` |
| Table 6.2, Listings C.1 to C.6 (gas contracts) | `../benchmark/JLAMP/` (contracts and test cases). The gas bounds were computed with GasTap by its authors and are not in this repository |
| Table 6.1 (naive vs path bounds) | gas bounds computed with GasTap by its authors, test cases from `RewardSystem_run/` |
| Figures 7.2, 7.3, Section 7.4 (first version of ChcViz, 187 contracts) | the ChcViz repository: https://github.com/MarcoDiIanni9631/CHCViz (`conversion_times.csv`) |
| Figures 7.4, 7.5 (paths of the tests on the graph) | `ch7_chcviz/RewardSystem_pages/` (open `RewardSystem_alltests_index.html`; Figure 7.5 is `..._highlighted.html`) |
| Figure 7.6 (Slither control-flow graph) | `ch7_chcviz/RewardSystem_slither_cfg/claimRewards.html` |
| Table C.1 (all the tests of `RewardSystem`) | `RewardSystem_run/yul/RewardSystem/RewardSystem.test_cases.json` and `RewardSystem_run/foundry_yul/forge.json` |
| Listings C.7, C.8 (one clause of `Bank` in SMT-LIB and Prolog) | `ch7_chcviz/bank_clause/` (`Bank.smt2` from solc 0.8.29, `Bank.pl` from Eldarica `eld -p`) |

