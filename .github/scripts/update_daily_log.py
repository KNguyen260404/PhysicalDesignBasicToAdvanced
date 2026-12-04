#!/usr/bin/env python3
"""Regenerate the auto-generated sections of README.md on `main`.

Reads every remote branch except `main` and writes two sections:
  * AUTO:BRANCHES - one row per member branch (last commit, author, commits ahead of main)
  * AUTO:LOG      - commits made on member branches, grouped by day (Vietnam time)

Only commits that are not already on `main` are listed, so the shared starting
history and the bot's own README updates never show up in the log.
Run from the repository root after `git fetch` of all branches.
"""
import os
import re
import subprocess
import sys
from collections import defaultdict
from datetime import datetime
from zoneinfo import ZoneInfo

TZ = ZoneInfo("Asia/Ho_Chi_Minh")
DAYS = 30
MAIN = "main"
README = "README.md"
REPO = os.environ.get("GITHUB_REPOSITORY", "KNguyen260404/PhysicalDesignBasicToAdvanced")
BOT_AUTHORS = {"github-actions[bot]"}
SEP = "\x1f"


def git(*args):
    return subprocess.run(["git", *args], check=True, capture_output=True,
                          text=True, encoding="utf-8").stdout


def member_branches():
    out = git("for-each-ref", "--format=%(refname:strip=3)", "refs/remotes/origin")
    return sorted((b for b in out.split() if b not in (MAIN, "HEAD")), key=str.lower)


def cell(text):
    return text.replace("|", "\\|").strip()


def fmt_time(ts, pattern):
    return datetime.fromtimestamp(int(ts), TZ).strftime(pattern)


def branch_link(b):
    return f"[`{b}`](https://github.com/{REPO}/tree/{b})"


def branches_section(branches):
    if not branches:
        return "_Chưa có nhánh thành viên nào._"
    rows = ["| Nhánh | Commit gần nhất | Người commit | Nội dung | Số commit (so với main) |",
            "|---|---|---|---|---|"]
    for b in branches:
        an, ct, s = git("log", "-1", f"--format=%an{SEP}%ct{SEP}%s", f"origin/{b}").strip().split(SEP, 2)
        ahead = git("rev-list", "--count", f"origin/{MAIN}..origin/{b}").strip()
        rows.append(f"| {branch_link(b)} | {fmt_time(ct, '%Y-%m-%d %H:%M')} | {cell(an)} | {cell(s)} | {ahead} |")
    return "\n".join(rows)


def log_section(branches):
    seen = set()
    by_day = defaultdict(list)
    for b in branches:
        out = git("log", f"origin/{b}", f"^origin/{MAIN}", "--no-merges",
                  f"--since={DAYS} days ago", f"--format=%H{SEP}%h{SEP}%an{SEP}%ct{SEP}%s")
        for line in out.splitlines():
            h, short, an, ct, s = line.split(SEP, 4)
            if h in seen or an in BOT_AUTHORS:
                continue
            seen.add(h)
            by_day[fmt_time(ct, "%Y-%m-%d")].append((int(ct), b, an, s, h, short))

    today = datetime.now(TZ).strftime("%Y-%m-%d")
    parts = []
    if today not in by_day:
        parts.append(f"### {today} (Hôm nay)\n\n_Hôm nay chưa có ai push._")
    if not by_day:
        parts.append(f"_Chưa có commit nào trên các nhánh thành viên trong {DAYS} ngày qua._")
    for day in sorted(by_day, reverse=True):
        title = f"### {day}" + (" (Hôm nay)" if day == today else "")
        rows = [title, "", "| Giờ | Nhánh | Người commit | Nội dung | Commit |", "|---|---|---|---|---|"]
        for ct, b, an, s, h, short in sorted(by_day[day], reverse=True):
            rows.append(f"| {fmt_time(ct, '%H:%M')} | {branch_link(b)} | {cell(an)} | {cell(s)} "
                        f"| [`{short}`](https://github.com/{REPO}/commit/{h}) |")
        parts.append("\n".join(rows))
    return "\n\n".join(parts)


def replace_block(text, name, body):
    pat = re.compile(rf"(<!-- AUTO:{name}:START -->)(.*?)(<!-- AUTO:{name}:END -->)", re.S)
    if not pat.search(text):
        sys.exit(f"README.md is missing the AUTO:{name} markers")
    return pat.sub(lambda m: f"{m.group(1)}\n{body}\n{m.group(3)}", text)


def main():
    branches = member_branches()
    with open(README, encoding="utf-8") as f:
        old = f.read()
    new = replace_block(old, "BRANCHES", branches_section(branches))
    new = replace_block(new, "LOG", log_section(branches))
    if new != old:
        with open(README, "w", encoding="utf-8", newline="\n") as f:
            f.write(new)
        print("README.md updated")
    else:
        print("README.md unchanged")


if __name__ == "__main__":
    main()
