"""Reads one run's transcript and check results, writes run.json; --summary prints the table."""
import json, os, re, sys


def measure(out, work, case, run):
    kit_files, kit_reads, tools, skill, result = {}, 0, {}, False, {}
    kit_calls, kit_shell, kit_context = set(), 0, 0
    path = os.path.join(out, "transcript.jsonl")
    for line in open(path, encoding="utf-8", errors="replace"):
        try:
            event = json.loads(line)
        except ValueError:
            continue
        if event.get("type") == "assistant":
            for block in event.get("message", {}).get("content", []):
                if block.get("type") != "tool_use":
                    continue
                tool, arg = block.get("name"), block.get("input", {})
                tools[tool] = tools.get(tool, 0) + 1
                if tool == "Skill" and "bootstrap-project" in str(arg.get("skill", "")):
                    skill = True
                if tool == "Read" and str(arg.get("file_path", "")).endswith("bootstrap-project/SKILL.md"):
                    skill = True
                if tool == "Read":
                    target = str(arg.get("file_path", "")).replace("\\", "/")
                    match = re.search(r"/skills/[^/]+/kit/(.+)$", target)
                    if match:
                        kit_reads += 1
                        kit_calls.add(block.get("id"))
                        if os.path.isfile(target):
                            kit_files[match.group(1)] = os.path.getsize(target)
                elif tool in ("Bash", "Grep", "Glob") and "/kit/" in json.dumps(arg).replace("\\\\", "/"):
                    kit_shell += 1
                    kit_calls.add(block.get("id"))
        elif event.get("type") == "user":
            content = event.get("message", {}).get("content", [])
            for block in content if isinstance(content, list) else []:
                if block.get("type") == "tool_result" and block.get("tool_use_id") in kit_calls:
                    body = block.get("content", "")
                    if isinstance(body, list):
                        body = "".join(part.get("text", "") for part in body if isinstance(part, dict))
                    kit_context += len(str(body).encode("utf-8", "replace"))
        elif event.get("type") == "result":
            result = event

    def read(name):
        try:
            return open(os.path.join(out, name)).read().strip()
        except OSError:
            return ""

    watch = {}
    for line in read("expect.txt").splitlines():
        found = re.match(r"WATCH (\S+) (-?\d+)$", line)
        if found:
            watch[found.group(1)] = int(found.group(2))
    data = {
        "case": case,
        "run": int(run),
        "skill_fired": skill,
        "ended": result.get("subtype", "agent run" if os.environ.get("TADPOLE_AGENT_RUN") else "no result event"),
        "turns": result.get("num_turns"),
        "cost_usd": round(result.get("total_cost_usd") or 0, 2),
        "seconds": int(read("seconds") or 0),
        "kit_files_read": len(kit_files),
        "kit_bytes_read": sum(kit_files.values()),
        "kit_read_calls": kit_reads,
        "kit_shell_calls": kit_shell,
        "kit_context_bytes": kit_context,
        "kit_files": sorted(kit_files),
        "tool_calls": tools,
        "verify_ok": read("verify.rc") == "0",
        "expect_ok": read("expect.rc") == "0",
        "expect_failures": [l for l in read("expect.txt").splitlines() if l.startswith("FAIL")],
        "verify_failures": [l for l in read("verify.txt").splitlines() if "| FAIL |" in l or "| WARN |" in l],
        "watch": watch,
    }
    data["passed"] = bool(skill and data["verify_ok"] and data["expect_ok"] and data["ended"] in ("success", "agent run"))
    json.dump(data, open(os.path.join(out, "run.json"), "w"), indent=2)
    return 0


def summary(out):
    runs = []
    for name in sorted(os.listdir(out)):
        path = os.path.join(out, name, "run.json")
        if os.path.isfile(path):
            runs.append(json.load(open(path)))
    json.dump(runs, open(os.path.join(out, "summary.json"), "w"), indent=2)
    # Kit bytes: what reached the context from the kit, counted from the results of every Read on a kit
    # file and every shell, grep or glob call that names the kit folder.
    print("| Case | Run | Pass | Verify | Expect | Kit bytes | Kit reads | Kit shell calls | Turns | Minutes | Cost |")
    print("|---|---|---|---|---|---|---|---|---|---|---|")
    for r in runs:
        yes = lambda b: "yes" if b else "NO"
        print("| %s | %d | %s | %s | %s | %d | %d | %d | %s | %.0f | $%.2f |" % (
            r["case"], r["run"], yes(r["passed"]), yes(r["verify_ok"]), yes(r["expect_ok"]),
            r["kit_context_bytes"], r["kit_read_calls"], r["kit_shell_calls"], r["turns"],
            r["seconds"] / 60.0, r["cost_usd"]))
    for r in runs:
        for line in r["verify_failures"] + r["expect_failures"]:
            print("%s-%d  %s" % (r["case"], r["run"], line))
        if r["watch"]:
            print("%s-%d  watch %s" % (r["case"], r["run"], json.dumps(r["watch"], sort_keys=True)))
    print("results: %s" % out)
    return 0 if runs and all(r["passed"] for r in runs) else 1


if __name__ == "__main__":
    if sys.argv[1] == "--summary":
        sys.exit(summary(sys.argv[2]))
    sys.exit(measure(*sys.argv[1:5]))
