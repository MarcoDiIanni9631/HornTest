#!/usr/bin/env python3
"""
add_type_ranges.py <contract.t_constr.pl>

yul2chc route. The CHCs model the EVM words as unbounded integers, and the
analysis starts from the body of the function (aux.pl), after the ABI
decoder. So nothing says that a parameter is in the range of its type, and
the meta-interpreter can choose -1 for a uint or 2 for a bool.

This step adds the range of each parameter (bool, uintN, intN, address) to
the constraints of every `incorrect` clause, as the decoder would reject any
other value. The parameter variables are found as in zmiout_parse.py
(find_param_letters): a conjunct M=N where N occurs nowhere else in the
clause; the parameters are the first ones, in reverse declaration order. If
there are fewer than the parameters, the clause is left as it is.
Needs <contract>.sol and <contract>.aux.pl in the same folder.
"""
import os, re, sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import zmiout_parse as zp


def type_range(t):
    m = re.fullmatch(r'(u?)int(\d*)', t or '')
    if m:
        b = int(m.group(2) or 256)
        return (0, 2 ** b - 1) if m.group(1) else (-2 ** (b - 1), 2 ** (b - 1) - 1)
    if t in ('address', 'address payable'):
        return 0, 2 ** 160 - 1
    if t == 'bool':
        return 0, 1
    return None


def func_of_aux(aux_path):
    m = re.search(r"'subO_fun_(\w+?)_\d+_Block", open(aux_path).read())
    return m.group(1) if m else None


def param_letters(cons, whole):
    letters = []
    for c in zp._split_top_level_atoms(cons, sep_word=False):
        mm = re.fullmatch(r'([A-Z][A-Za-z0-9]*)=([A-Z][A-Za-z0-9]*)', c.strip())
        if not mm:
            continue
        occ = re.findall(rf'(?<![A-Za-z0-9_]){mm.group(2)}(?![A-Za-z0-9_])', whole)
        if len(occ) == 1:
            letters.append(mm.group(1))
    return letters


def main():
    path = sys.argv[1]
    base = path[:-len('.t_constr.pl')]
    sol = open(base + '.sol').read()
    func = func_of_aux(base + '.aux.pl')
    args = zp.parse_func_args(sol, func) if func else []
    types = zp.parse_func_arg_types(sol, func) if func else {}
    # 'address payable x' -> parse_func_arg_types gives 'address'
    ranges = [type_range(types.get(a)) for a in args]
    if not args or not any(ranges):
        print(f"[types] {func}: no parameter with a range")
        return
    text = open(path).read()
    done = skipped = 0

    def fix(m):
        nonlocal done, skipped
        # the parameters come first; a later M=N of the same form is an
        # equality of the body
        letters = param_letters(m.group(1), m.group(0))[:len(args)][::-1]
        if len(letters) != len(args):
            skipped += 1
            return m.group(0)
        extra = []
        for v, r in zip(letters, ranges):
            if r:
                extra += [f"{v}>={r[0]}", f"{v}=<{r[1]}"]
        done += 1
        return m.group(0).replace('constr((', 'constr((' + ', '.join(extra) + ', ', 1)

    text = re.sub(r'^incorrect\s*:-\s*constr\(\((.*?)\)\),(.*)\.\s*$', fix, text, flags=re.MULTILINE)
    open(path, 'w').write(text)
    print(f"[types] {func}({', '.join(f'{types.get(a)} {a}' for a in args)}): "
          f"ranges added to {done} incorrect clauses, {skipped} left as they were")


if __name__ == '__main__':
    main()
