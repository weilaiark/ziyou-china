#!/usr/bin/env python3
"""Turns the emulator smoothness run (ziyou-perf.sh) into markdown.
usage: ziyou-perf-report.py <work dir> <out.md>"""
import json
import os
import re
import statistics
import sys

work, out = sys.argv[1], sys.argv[2]


def read(name):
    try:
        with open(os.path.join(work, name), encoding="utf-8", errors="replace") as f:
            return f.read()
    except OSError:
        return ""


lines = []
add = lines.append
add("## perf (Android emulator, profile build)")
add("")
add("```")
add(read("status.txt").strip())
add(read("device.txt").strip())
add("```")

log = read("perf-logcat.txt")
rows, meta, steps = [], None, []
for raw in log.splitlines():
    m = re.search(r"XBPERF (\{.*\})\s*$", raw)
    if m:
        try:
            rows.append(json.loads(m.group(1)))
        except ValueError:
            pass
    m = re.search(r"XBPERF_META (\{.*\})\s*$", raw)
    if m:
        try:
            meta = json.loads(m.group(1))
        except ValueError:
            pass
    m = re.search(r"XBPERF_STEP (.*)$", raw)
    if m:
        steps.append(m.group(1).strip())

if rows:
    add("")
    add("ms per frame (build = UI thread, raster = GPU thread; budget 16.7 ms at 60 Hz, 8.3 ms at 120 Hz)")
    add("")
    add("| scenario | frames | build avg/p90/p99/max | raster avg/p90/p99/max | >16.7 | >8.3 | jank | >33 |")
    add("|---|---|---|---|---|---|---|---|")
    for r in rows:
        add("| {name} | {frames} | {build_avg}/{build_p90}/{build_p99}/{build_max} | "
            "{raster_avg}/{raster_p90}/{raster_p99}/{raster_max} | {over16_pct}% | {over8_pct}% | "
            "{jank} | {severe} |".format(**r) + (" ERROR: " + r["error"] if r.get("error") else ""))
else:
    add("")
    add("no XBPERF results")
if meta:
    add("")
    add("```")
    add("meta: " + json.dumps(meta, ensure_ascii=False))
    add("```")
if steps:
    add("")
    add("```")
    add("\n".join(steps))
    add("```")

cold = read("cold.txt").strip()
if cold:
    totals, firsts, readies = [], [], []
    for ln in cold.splitlines():
        if ln.startswith("run=1 "):
            continue  # first launch after install: not a normal cold start
        m = re.search(r"total=(\d+)", ln)
        if m:
            totals.append(int(m.group(1)))
        m = re.search(r"first_ms=(\d+)", ln)
        if m:
            firsts.append(int(m.group(1)))
        m = re.search(r"home_ready_ms=(\d+)", ln)
        if m:
            readies.append(("home", int(m.group(1))))
    add("")
    add("cold start, real app (profile x86_64), login saved; run 1 = first launch after install")
    add("")
    add("```")
    add(cold)
    if totals:
        add("median of runs 2+: am start TotalTime %d ms" % statistics.median(totals))
    if firsts:
        add("median first Flutter frame (since process start) %d ms" % statistics.median(firsts))
    ready = [v for k, v in readies if k == "home"]
    if ready:
        add("median home ready (since process start) %d ms" % statistics.median(ready))
    add("```")

for name in ("meminfo-perf.txt", "meminfo-app.txt"):
    mem = read(name)
    keep = [ln.strip() for ln in mem.splitlines()
            if re.match(r"\s*(TOTAL PSS|TOTAL RSS|TOTAL:|Native Heap|Dalvik Heap|Graphics|Code|Stack|Java Heap)", ln)]
    if keep:
        add("")
        add("%s:" % name)
        add("```")
        add("\n".join(keep[:12]))
        add("```")

crash = [ln for ln in log.splitlines() if "AndroidRuntime" in ln or "FATAL" in ln or " F DEBUG" in ln]
errs = [ln for ln in log.splitlines()
        if re.search(r"EXCEPTION CAUGHT|Exception|Error:|══╡|Test failed|Some tests failed", ln)]
if crash or errs:
    add("")
    add("log problems:")
    add("```")
    add("\n".join((crash + errs)[:60]))
    add("```")
tail = log.splitlines()[-40:]
if not rows and tail:
    add("")
    add("logcat tail:")
    add("```")
    add("\n".join(tail))
    add("```")
for name in ("build-perf-test.log", "build-app-x64.log"):
    b = read(name)
    if b and "app-profile.apk" not in b:
        add("")
        add("%s (tail):" % name)
        add("```")
        add("\n".join(b.splitlines()[-60:]))
        add("```")

os.makedirs(os.path.dirname(out), exist_ok=True)
with open(out, "w", encoding="utf-8") as f:
    f.write("\n".join(lines) + "\n")
print("\n".join(lines))
