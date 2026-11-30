"""SmartHornTest online demo.

Upload (or paste) a Solidity contract, choose the function, and get:
  - the test cases found by SmartHornTest (yul2chc route, and SolCMC route),
    with their input constraints;
  - the result of the Foundry tests on the original contract;
  - the ChcViz pages: CHC graph with the path of each test, and the
    control-flow graph of the Solidity source.

One analysis at a time; short timeout, because this is a demo.
"""
import html
import json
import os
import re
import shutil
import subprocess
import threading
import time
import uuid

from flask import Flask, abort, redirect, request, send_from_directory

SHT = "/opt/smt/smarthorntest"
JOBS = os.environ.get("JOBS_DIR", "/tmp/jobs")
TIMEOUT = int(os.environ.get("DEMO_TIMEOUT", "300"))      # interpreter timeout (s)
MAXDEPTH = int(os.environ.get("DEMO_MAXDEPTH", "100"))
MAX_SOURCE = 20_000                                        # bytes
KEEP_JOBS = 50

app = Flask(__name__)
lock = threading.Lock()
os.makedirs(JOBS, exist_ok=True)

EXAMPLE = """// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract RewardSystem {
    uint256 public currentBalance;

    function claimRewards(uint256 points) public {
        require(points > 0, "Points must be greater than zero");

        if (points < 10) {
            for (uint256 i = 0; i < points; i++) {
                currentBalance += points;
            }
        } else {
            currentBalance = currentBalance + (points * 2);
        }

        assert(currentBalance < 5);
    }
}
"""

STYLE = """
<style>
:root{--bg:#fff;--fg:#1d1d1f;--mut:#666;--line:#ddd;--hd:#f3f3f5;--ok:#1a7f37;--bad:#c62828;--acc:#2457c5}
@media (prefers-color-scheme:dark){:root{--bg:#1b1b1d;--fg:#eee;--mut:#aaa;--line:#3a3a3d;--hd:#26262a;--ok:#4cc76a;--bad:#ff6b6b;--acc:#7aa2ff}}
body{background:var(--bg);color:var(--fg);font:15px/1.5 system-ui,sans-serif;max-width:1000px;margin:0 auto;padding:16px}
h1{font-size:24px}h2{font-size:18px;margin-top:28px}
textarea{width:100%;height:340px;font:13px/1.4 ui-monospace,monospace;background:var(--hd);color:var(--fg);border:1px solid var(--line);padding:8px;box-sizing:border-box}
input,select,button{font-size:15px;padding:6px 10px}
button{background:var(--acc);color:#fff;border:0;border-radius:4px;cursor:pointer}
table{border-collapse:collapse;width:100%}th,td{border:1px solid var(--line);padding:6px 8px;text-align:left;vertical-align:top}
th{background:var(--hd)}code,pre{font-size:13px}pre{background:var(--hd);padding:8px;overflow-x:auto}
.ok{color:var(--ok);font-weight:600}.bad{color:var(--bad);font-weight:600}.mut{color:var(--mut)}
a{color:var(--acc)}
</style>"""


def page(title, body, head=""):
    return f"<!doctype html><html><head>{head}<meta charset='utf-8'><meta name='viewport' content='width=device-width, initial-scale=1'><title>{html.escape(title)}</title>{STYLE}</head><body>{body}</body></html>"


@app.get("/")
def index():
    body = f"""
<h1>SmartHornTest</h1>
<p>Test generation for Solidity smart contracts from Constrained Horn Clauses.
Paste a contract with at least one <code>assert</code> in a public function.
Each path found becomes a test case: a <b>negative</b> test makes an assert fail,
a <b>positive</b> test ends without failing any assert.</p>
<form method="post" action="/run">
<textarea name="source" spellcheck="false">{html.escape(EXAMPLE)}</textarea>
<p>Function (yul2chc route): <input name="function" value="claimRewards" size="24">
&nbsp; Routes: <select name="routes"><option value="both">yul2chc and SolCMC</option>
<option value="yul">yul2chc only</option><option value="solcmc">SolCMC only</option></select>
&nbsp; <button type="submit">Run</button></p>
</form>
<p class="mut">Demo limits: {TIMEOUT} s per route, depth bound {MAXDEPTH}, one analysis at a time,
one call at a time (no sequences of transactions), no arrays, mappings or structs in the parameters.
Source code: <a href="https://github.com/MarcoDiIanni9631/SmartHornTest">github.com/MarcoDiIanni9631/SmartHornTest</a>.</p>
"""
    return page("SmartHornTest", body)


def contract_name(src):
    names = re.findall(r"^\s*contract\s+([A-Za-z_]\w*)", src, re.M)
    return names[-1] if names else None


def prune_jobs():
    jobs = sorted((os.path.join(JOBS, d) for d in os.listdir(JOBS)), key=os.path.getmtime)
    for d in jobs[:-KEEP_JOBS]:
        shutil.rmtree(d, ignore_errors=True)


@app.post("/run")
def run():
    src = request.form.get("source", "")
    func = request.form.get("function", "").strip()
    routes = request.form.get("routes", "both")
    if not src.strip() or len(src.encode()) > MAX_SOURCE:
        return page("Error", "<p class='bad'>The contract is empty or too long.</p><p><a href='/'>Back</a></p>"), 400
    name = contract_name(src)
    if not name:
        return page("Error", "<p class='bad'>No <code>contract</code> found.</p><p><a href='/'>Back</a></p>"), 400
    if func and not re.fullmatch(r"[A-Za-z_]\w*", func):
        return page("Error", "<p class='bad'>Invalid function name.</p><p><a href='/'>Back</a></p>"), 400
    if routes not in ("both", "yul", "solcmc"):
        routes = "both"
    if not lock.acquire(blocking=False):
        return page("Busy", "<p>Another analysis is running. Please try again in a few minutes.</p><p><a href='/'>Back</a></p>"), 503
    try:
        prune_jobs()
        job = uuid.uuid4().hex[:12]
        d = os.path.join(JOBS, job)
        os.makedirs(d)
        with open(os.path.join(d, f"{name}.sol"), "w") as f:
            f.write(src)
        with open(os.path.join(d, "request.json"), "w") as f:
            json.dump({"name": name, "function": func, "routes": routes}, f)
        threading.Thread(target=work, args=(d, name, func, routes), daemon=True).start()
    except Exception:
        lock.release()
        raise
    return redirect(f"/job/{job}", code=303)


def work(d, name, func, routes):
    """Runs in the background; the lock is released at the end."""
    try:
        cmd = ["bash", f"{SHT}/smarthorntest_completo.sh", f"{name}.sol", "-t", str(TIMEOUT), "-d", str(MAXDEPTH)]
        if func:
            cmd += ["-f", func]
        if routes != "both":
            cmd += ["-s", routes]
        t0 = time.time()
        try:
            with open(os.path.join(d, "run.log"), "w") as log:
                subprocess.run(cmd, cwd=d, stdout=log, stderr=subprocess.STDOUT, timeout=3 * TIMEOUT + 240)
            graphs(d, name)
        except subprocess.TimeoutExpired:
            pass
        with open(os.path.join(d, "meta.json"), "w") as f:
            json.dump({"name": name, "function": func, "routes": routes, "seconds": round(time.time() - t0)}, f)
    finally:
        lock.release()


def graphs(d, name):
    """ChcViz pages for the yul2chc route: CHC graph with the test paths,
    and the Solidity control-flow graph."""
    y = os.path.join(d, f"{name}_completo", "yul", name)
    tpl = os.path.join(y, f"{name}.t.pl")
    if not os.path.isfile(tpl):
        return
    with open(os.path.join(d, "graph.log"), "w") as log:
        for script in (["step7_graph.sh", tpl], ["step9_highlight.sh", "--all-tests", tpl],
                       ["step10_sol_cfg.sh", os.path.join(y, f"{name}.sol")]):
            subprocess.run(["bash", f"script/{script[0]}"] + script[1:], cwd=SHT,
                           stdout=log, stderr=subprocess.STDOUT, timeout=300)


def tests_table(path):
    if not os.path.isfile(path):
        return "<p class='mut'>No test cases (see the log below).</p>"
    d = json.load(open(path))
    rows = []
    for fn in d.get("functions", []):
        for t in fn.get("test_cases", []):
            kind = t.get("kind", "")
            cls = "bad" if kind == "negative" else "ok"
            vals = ", ".join(t.get("concrete_values", []))
            cons = " &and; ".join(html.escape(c) for c in t.get("constraints_clpq_start", []))
            rows.append(f"<tr><td>{t.get('id')}</td><td>{html.escape(fn.get('signature',''))}</td>"
                        f"<td class='{cls}'>{kind}</td><td><code>{html.escape(vals)}</code></td><td><code>{cons}</code></td></tr>")
    if not rows:
        return "<p class='mut'>No test cases.</p>"
    return ("<table><tr><th>#</th><th>function</th><th>kind</th><th>values</th><th>input constraint</th></tr>"
            + "".join(rows) + "</table>")


@app.get("/job/<job>")
def result(job):
    if not re.fullmatch(r"[0-9a-f]{12}", job):
        abort(404)
    d = os.path.join(JOBS, job)
    if not os.path.isdir(d):
        abort(404)
    done = os.path.isfile(os.path.join(d, "meta.json"))
    meta = json.load(open(os.path.join(d, "meta.json" if done else "request.json")))
    name = meta["name"]
    base = os.path.join(d, f"{name}_completo")
    body = [f"<p><a href='/'>&larr; New contract</a></p><h1>{html.escape(name)}</h1>"]
    if done:
        body.append(f"<p class='mut'>Finished in {meta['seconds']} s.</p>")
    else:
        body.append(f"<p><b>Running...</b> This page reloads every 10 seconds. "
                    f"It can take up to {2 * TIMEOUT // 60 + 3} minutes.</p>")
    for route, label, jpath in (("yul", "yul2chc route", os.path.join(base, "yul", name, f"{name}.test_cases.json")),
                                ("solcmc", "SolCMC route", os.path.join(base, "solcmc", name, f"{name}.test_cases.json"))):
        if meta.get("routes") not in (None, "both", route):
            continue
        body.append(f"<h2>{label}</h2>" + (tests_table(jpath) if done else "<p class='mut'>...</p>"))
    idx = os.path.join(base, "yul", name, "dot_dias", f"{name}_alltests_index.html")
    cfg = os.path.join(base, "yul", name, "dot_dias", "sol_cfg", "index.html")
    links = []
    if os.path.isfile(idx):
        links.append(f"<a href='/job/{job}/files/{name}_completo/yul/{name}/dot_dias/{name}_alltests_index.html'>CHC graph with the path of each test</a>")
    if os.path.isfile(cfg):
        links.append(f"<a href='/job/{job}/files/{name}_completo/yul/{name}/dot_dias/sol_cfg/index.html'>Control-flow graph of the Solidity source</a>")
    if links:
        body.append("<h2>ChcViz</h2><ul>" + "".join(f"<li>{l}</li>" for l in links) + "</ul>")
    log = os.path.join(d, "run.log")
    if os.path.isfile(log):
        text = open(log, errors="replace").read()[-20000:]
        body.append("<h2>Log (with the Foundry results)</h2><pre>" + html.escape(text) + "</pre>")
    head = "" if done else "<meta http-equiv='refresh' content='10'>"
    return page(name, "".join(body), head)


@app.get("/job/<job>/files/<path:p>")
def files(job, p):
    if not re.fullmatch(r"[0-9a-f]{12}", job):
        abort(404)
    return send_from_directory(os.path.join(JOBS, job), p)


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=int(os.environ.get("PORT", "7860")))
