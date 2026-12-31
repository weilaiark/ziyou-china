#!/usr/bin/env python3
"""Turns the emulator smoothness run (ziyou-perf.sh) into markdown.
A = before the smoothness work (tools/perf_baseline), B = this commit; both
run interleaved on the same emulator, 3 passes each; tables show the median
of the passes per scenario.
usage: ziyou-perf-report.py <work dir> <out.md>"""
import glob
import json
import os
import re
import statistics
import sys

work, out = sys.argv[1], sys.argv[2]


def read(path):
    try:
        with open(path, encoding="utf-8", errors="replace") as f:
            return f.read()
    except OSError:
        return ""


def med(values):
    values = [v for v in values if v is not None]
    return round(statistics.median(values), 1) if values else None


lines = []
add = lines.append
add("## perf (Android emulator, profile build)")
add("")
add("```")
add(read(os.path.join(work, "status.txt")).strip())
add(read(os.path.join(work, "device.txt")).strip())
add("```")

# variant -> scenario -> list of result dicts (one per pass)
results = {}
metas = []
problems = []
for path in sorted(glob.glob(os.path.join(work, "perf-logcat-*.txt"))):
    tag = os.path.basename(path)[len("perf-logcat-"):-len(".txt")]
    variant = tag[:1]
    log = read(path)
    starts = log.count("XBPERF_START")
    for raw in log.splitlines():
        m = re.search(r"XBPERF (\{.*\})\s*$", raw)
        if m:
            try:
                r = json.loads(m.group(1))
            except ValueError:
                continue
            results.setdefault(variant, {}).setdefault(r["name"], []).append(r)
        m = re.search(r"XBPERF_META (\{.*\})\s*$", raw)
        if m:
            try:
                metas.append((tag, starts, json.loads(m.group(1))))
            except ValueError:
                pass
        if re.search(r"AndroidRuntime|FATAL|EXCEPTION CAUGHT|Test failed|Some tests failed", raw):
            problems.append("%s: %s" % (tag, raw.strip()))
    if "XBPERF_DONE" not in log:
        problems.append("%s: no XBPERF_DONE; tail: %s" % (tag, " | ".join(log.splitlines()[-8:])))

order = []
for v in ("A", "B"):
    for name in results.get(v, {}):
        if name not in order:
            order.append(name)


def cell(v, name, key):
    rows = results.get(v, {}).get(name, [])
    return med([r.get(key) for r in rows if not r.get("error")])


if order:
    add("")
    add("Median of the passes. ms per frame: build = UI thread, raster = GPU thread "
        "(SwiftShader software rendering here). A = before, B = after.")
    add("")
    add("| scenario | build p90 A→B | build p99 A→B | build max A→B | raster p90 A→B | "
        "raster max A→B | >16.7 ms % A→B | >33 ms frames A→B | errors |")
    add("|---|---|---|---|---|---|---|---|---|")
    for name in order:
        errs = sum(1 for v in ("A", "B") for r in results.get(v, {}).get(name, []) if r.get("error"))
        def ab(key):
            return "%s → %s" % (cell("A", name, key), cell("B", name, key))
        add("| %s | %s | %s | %s | %s | %s | %s | %s | %s |" % (
            name, ab("build_p90"), ab("build_p99"), ab("build_max"), ab("raster_p90"),
            ab("raster_max"), ab("over16_pct"), ab("severe"), errs or ""))
    add("")
    add("All passes (build avg/p90/p99/max | raster avg/p90/p99/max | frames):")
    add("```")
    for v in ("A", "B"):
        for name in order:
            for i, r in enumerate(results.get(v, {}).get(name, []), 1):
                add("%s%d %-28s %6s/%6s/%6s/%6s | %6s/%6s/%6s/%6s | %4s%s" % (
                    v, i, name, r["build_avg"], r["build_p90"], r["build_p99"], r["build_max"],
                    r["raster_avg"], r["raster_p90"], r["raster_p99"], r["raster_max"], r["frames"],
                    "  ERROR " + r["error"] if r.get("error") else ""))
    add("```")
else:
    add("")
    add("no XBPERF results")
if metas:
    add("")
    add("```")
    for tag, starts, m in metas:
        add("%s starts=%d rss_mb=%s max_rss_mb=%s requests=%s notes=%s" % (
            tag, starts, m.get("rss_mb"), m.get("max_rss_mb"), m.get("requests"),
            json.dumps(m.get("notes"), ensure_ascii=False)[:600]))
    add("```")

cold = read(os.path.join(work, "cold.txt")).strip()
if cold:
    add("")
    add("cold start, real app (profile x86_64), login saved, ms since process start; "
        "run 1 of each variant = first launch after install (left out of the medians)")
    add("")
    add("```")
    add(cold)
    per = {}
    for ln in cold.splitlines():
        m = re.match(r"variant=(\w) run=(\d+) (.*)", ln)
        if not m or m.group(2) == "1":
            continue
        for k, v in re.findall(r"(\w+)=(-?\d+)", m.group(3)):
            per.setdefault(m.group(1), {}).setdefault(k, []).append(int(v))
    keys = []
    for v in per.values():
        for k in v:
            if k not in keys:
                keys.append(k)
    for k in keys:
        add("median %-14s A %s  B %s" % (k, med(per.get("A", {}).get(k, [])), med(per.get("B", {}).get(k, []))))
    add("```")

for path in sorted(glob.glob(os.path.join(work, "meminfo-*.txt"))):
    keep = [ln.strip() for ln in read(path).splitlines()
            if re.match(r"\s*(TOTAL PSS|Native Heap:|Java Heap:|Graphics:)", ln)]
    if keep:
        add("")
        add("%s: %s" % (os.path.basename(path), " | ".join(re.sub(r"\s+", " ", k) for k in keep)))

if problems:
    add("")
    add("log problems:")
    add("```")
    add("\n".join(problems[:60]))
    add("```")
for path in sorted(glob.glob(os.path.join(work, "build-*.log"))):
    b = read(path)
    if b and "app-profile.apk" not in b:
        add("")
        add("%s (tail):" % os.path.basename(path))
        add("```")
        add("\n".join(b.splitlines()[-60:]))
        add("```")

os.makedirs(os.path.dirname(out), exist_ok=True)
with open(out, "w", encoding="utf-8") as f:
    f.write("\n".join(lines) + "\n")
print("\n".join(lines))
