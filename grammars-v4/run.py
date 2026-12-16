#!/usr/bin/env python3
"""Runs the grammars of antlr/grammars-v4 through Lindeboom (issue 40).

    grammars-v4/run.py [PROJECT...]

For each grammar project (a directory with a desc.xml), or the ones named: converts its
.g4 files with Convert, checks the result with `lindeboom check`, and parses its
examples with `lindeboom parse` from the start rule that desc.xml or pom.xml names.
An example with a non-empty `.errors` file next to it, or in a test named
"Negative...", is expected to fail, as in grammars-v4's own tests.

Writes grammars-v4/out/ (not checked in): per project the grammar, the converter's
notes and the results. Then grammars-v4/report.md, the summary.
"""

import concurrent.futures
import fnmatch
import glob
import os
import re
import subprocess
import sys
import time

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
LINDEBOOM = os.path.join(ROOT, "bin", "lindeboom-pst")
CONVERT = os.path.join(HERE, "out", "Convert")
OUT = os.path.join(HERE, "out")
TIMEOUT = 30
SKIPPED_SUFFIXES = (".errors", ".tree", ".txt.tree", ".md")


def checkout():
    return subprocess.run([os.path.join(HERE, "fetch.sh")], check=True,
                          capture_output=True, text=True).stdout.strip()


def projects(base):
    found = []
    for path in glob.glob(os.path.join(base, "**", "desc.xml"), recursive=True):
        directory = os.path.dirname(path)
        rel = os.path.relpath(directory, base)
        if rel.startswith("_") or "/examples/" in "/" + rel + "/":
            continue
        found.append(rel)
    return sorted(found)


def tag(text, name):
    m = re.search(r"<%s>(.*?)</%s>" % (name, name), text, re.S)
    return m.group(1).strip() if m else None


def without_comments(text):
    return re.sub(r"<!--.*?-->", "", text, flags=re.S)


def start_rule(directory):
    desc = without_comments(open(os.path.join(directory, "desc.xml")).read())
    rule = tag(desc, "entry-point")
    if not rule and os.path.exists(os.path.join(directory, "pom.xml")):
        rule = tag(without_comments(open(os.path.join(directory, "pom.xml")).read()), "entryPoint")
    return rule


def expand(directory, patterns):
    """The files of `patterns`, a desc.xml inputs list with ! for exclusions."""
    included, excluded = set(), []
    for pattern in patterns.split(";"):
        pattern = pattern.strip()
        if not pattern:
            continue
        if pattern.startswith("!"):
            excluded.append(pattern[1:])
        else:
            for path in glob.glob(os.path.join(directory, pattern), recursive=True):
                if os.path.isfile(path):
                    included.add(os.path.relpath(path, directory))
    return sorted(p for p in included if not any(fnmatch.fnmatch(p, x) for x in excluded))


def examples(directory):
    """(file, expected to fail) for the examples of a project."""
    desc = without_comments(open(os.path.join(directory, "desc.xml")).read())
    tests = re.findall(r"<test>(.*?)</test>", desc, re.S)
    chosen = {}
    if tests:
        for test in tests:
            inputs = tag(test, "inputs")
            if not inputs:
                continue
            negative = (tag(test, "name") or "").lower().startswith("negative")
            for f in expand(directory, inputs):
                chosen[f] = chosen.get(f, False) or negative
    else:
        for f in expand(directory, "examples/**/*"):
            chosen[f] = False
    result = []
    for f, negative in sorted(chosen.items()):
        if f.endswith(SKIPPED_SUFFIXES):
            continue
        errors = os.path.join(directory, f + ".errors")
        fails = negative or (os.path.exists(errors) and os.path.getsize(errors) > 0)
        result.append((f, fails))
    return result


def run(command):
    started = time.time()
    try:
        p = subprocess.run(command, capture_output=True, text=True, timeout=TIMEOUT,
                           errors="replace")
        return p.returncode, p.stdout + p.stderr, time.time() - started
    except subprocess.TimeoutExpired:
        return None, "timeout", time.time() - started


def project(base, rel):
    directory = os.path.join(base, rel)
    out = os.path.join(OUT, rel)
    os.makedirs(out, exist_ok=True)
    r = {"project": rel, "notes": {}, "examples": 0, "passed": 0, "failed": 0,
         "timeouts": 0, "seconds": 0.0, "stage": "", "message": ""}
    code, text, _ = run([CONVERT, directory, out])
    if code != 0:
        r["stage"], r["message"] = "convert", text.strip().splitlines()[-1] if text.strip() else "?"
        return r
    name, first = (text.strip().split("\t") + [""])[:2]
    for line in open(os.path.join(out, "notes.tsv")):
        kind = line.split("\t")[0]
        r["notes"][kind] = r["notes"].get(kind, 0) + 1
    grammar = os.path.join(out, name + ".ldb")
    code, text, _ = run([LINDEBOOM, "check", grammar])
    open(os.path.join(out, "check.txt"), "w").write(text)
    r["warnings"] = text.count(": warning:")
    if code != 0:
        errors = [l for l in text.splitlines() if ": error:" in l]
        r["stage"] = "check"
        r["message"] = errors[0].split(": error: ", 1)[1] if errors else text.strip()[-200:]
        return r
    rule = start_rule(directory) or first
    if not first:
        r["stage"], r["message"] = "lexer-only", "no parser rules"
        return r
    lines = []
    for f, fails in examples(directory):
        code, text, seconds = run([LINDEBOOM, "parse", "-r", rule, grammar, os.path.join(directory, f)])
        r["examples"] += 1
        r["seconds"] += seconds
        if code is None:
            r["timeouts"] += 1
            outcome = "timeout"
        else:
            failed = code != 0
            outcome = "ok" if failed == fails else ("unexpected-error" if failed else "missed-error")
            if outcome == "ok":
                r["passed"] += 1
            else:
                r["failed"] += 1
        first_line = text.strip().splitlines()[0] if text.strip() else ""
        lines.append("%s\t%s\t%.2f\t%s\n" % (outcome, f, seconds, first_line))
    open(os.path.join(out, "examples.tsv"), "w").writelines(lines)
    r["stage"] = "parsed" if r["examples"] and r["failed"] == 0 and r["timeouts"] == 0 else (
        "examples" if r["examples"] else "no-examples")
    return r


def report(results):
    stages = {}
    for r in results:
        stages[r["stage"]] = stages.get(r["stage"], 0) + 1
    notes, grammars_with = {}, {}
    for r in results:
        for kind, n in r["notes"].items():
            notes[kind] = notes.get(kind, 0) + n
            grammars_with[kind] = grammars_with.get(kind, 0) + 1
    examples = sum(r["examples"] for r in results)
    passed = sum(r["passed"] for r in results)
    lines = ["# grammars-v4 in Lindeboom", "",
             "Written by `grammars-v4/run.py` (issue 40); the commit is in `fetch.sh`.", "",
             "## Summary", "",
             "| Projects | % |", "|---|---|"]
    order = ["parsed", "examples", "no-examples", "lexer-only", "check", "convert"]
    meaning = {"parsed": "all examples as ANTLR", "examples": "some examples differ",
               "no-examples": "checked, no examples", "lexer-only": "a lexer grammar only",
               "check": "`lindeboom check` fails", "convert": "the converter fails"}
    for s in order:
        if s in stages:
            lines.append("| %s: %d | %.0f%% |" % (meaning[s], stages[s], 100.0 * stages[s] / len(results)))
    lines += ["", "Examples: %d of %d parse as ANTLR expects." % (passed, examples), "",
              "## What the converter drops or changes", "",
              "Each kind of construct that Lindeboom has no form for, with the number of",
              "grammars that have it and how often it occurs. These decide what Lindeboom",
              "should support.", "",
              "| Kind | Grammars | Occurrences |", "|---|---|---|"]
    for kind in sorted(notes, key=lambda k: (-grammars_with[k], k)):
        lines.append("| %s | %d | %d |" % (kind, grammars_with[kind], notes[kind]))
    check_errors = {}
    for r in results:
        if r["stage"] in ("check", "convert"):
            key = re.sub(r"'[^']*'", "'…'", r["message"])
            check_errors.setdefault(key, []).append(r["project"])
    lines += ["", "## Why grammars fail to convert or check", "",
              "| Message | Grammars | Some of them |", "|---|---|---|"]
    for key, names in sorted(check_errors.items(), key=lambda kv: -len(kv[1])):
        lines.append("| %s | %d | %s |" % (key.replace("|", "\\|"), len(names), ", ".join(names[:4])))
    lines += ["", "## Per project", "",
              "| Project | Result | Examples | Time (s) | Notes |", "|---|---|---|---|---|"]
    for r in results:
        detail = "%d/%d" % (r["passed"], r["examples"]) if r["examples"] else ""
        if r["timeouts"]:
            detail += ", %d timeouts" % r["timeouts"]
        noted = ", ".join("%s %d" % kv for kv in sorted(r["notes"].items()))
        result = r["stage"] if r["stage"] not in ("check", "convert") else "%s: %s" % (r["stage"], r["message"])
        lines.append("| %s | %s | %s | %.1f | %s |" % (r["project"], result.replace("|", "\\|"), detail,
                                                       r["seconds"], noted))
    open(os.path.join(HERE, "report.md"), "w").write("\n".join(lines) + "\n")


def main():
    base = checkout()
    os.makedirs(OUT, exist_ok=True)
    subprocess.run([os.environ.get("PST", "pst"), "release", os.path.join(HERE, "Convert.pst"),
                    "-o", CONVERT], check=True, capture_output=True)
    names = sys.argv[1:] or projects(base)
    with concurrent.futures.ThreadPoolExecutor(os.cpu_count()) as pool:
        results = list(pool.map(lambda rel: project(base, rel), names))
    report(results)
    for r in results:
        print("%-40s %s %s" % (r["project"], r["stage"], r["message"][:60]))


if __name__ == "__main__":
    main()
