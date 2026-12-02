#!/usr/bin/env python3
"""Summary of results.csv: the numbers of the CHC-COMP table in the thesis.
Usage: python3 experiments/chccomp/summary.py"""
import csv, os

rows = list(csv.DictReader(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "results.csv"))))
ANS = ("sat", "unsat")
for track in ("LIA", "LIA-Lin"):
    r = [x for x in rows if x["track"] == track]
    z = [x for x in r if x["z3"] in ANS]
    h = [x for x in r if x["horntest"] in ANS]
    n = lambda l, v, k: sum(1 for x in l if x[k] == v)
    print(f"{track}: {len(r)} problems")
    print(f"  not translated                  {n(r, 'no', 'translated')}")
    print(f"  answered by Z3 (sat / unsat)    {len(z)} ({n(z, 'sat', 'z3')} / {n(z, 'unsat', 'z3')})")
    print(f"  answered by HornTest (sat/unsat) {len(h)} ({n(h, 'sat', 'horntest')} / {n(h, 'unsat', 'horntest')})")
    print(f"    same answer as Z3             {sum(1 for x in h if x['z3'] == x['horntest'])}")
    print(f"    answered only by HornTest     {sum(1 for x in h if x['z3'] not in ANS)}")
    print(f"    different answer from Z3      {sum(1 for x in h if x['z3'] in ANS and x['z3'] != x['horntest'])}")
    print(f"  unsat with more than one derivation of false "
          f"{sum(1 for x in h if x['horntest'] == 'unsat' and int(x['derivations_of_false']) > 1)}")
