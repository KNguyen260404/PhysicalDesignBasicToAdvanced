#!/usr/bin/env python3
"""Create a member branch from the ADD_MEMBER form.

Inputs (environment variables, set by .github/workflows/add-member.yml):
  GITHUB_LINK   - https://github.com/<user> or just <user>
  FULL_NAME     - Vietnamese order, family name first: "Võ Hoàng Khôi Nguyên"
  ORGANIZATION  - company or university, e.g. "QG", "HCMUT"
  TEMPLATE_BRANCH - branch whose top-level folders are copied (empty) into the new branch

Branch name = <given name><family name>_<organization>, without diacritics:
  "Võ Hoàng Khôi Nguyên", "QG"  ->  NguyenVo_QG

The new branch starts from main (so it carries the workflow files that keep the
daily log on main up to date), gets one empty folder per template folder
(with a .gitkeep, since git cannot store empty folders) and a README.md that
says "Welcome <branch>!!". Run from the root of a clone of main.
"""
import os
import re
import subprocess
import sys
import unicodedata


def git(*args, check=True):
    return subprocess.run(["git", *args], check=check, capture_output=True,
                          text=True, encoding="utf-8")


def fail(msg):
    print(f"::error::{msg}")
    sys.exit(1)


def strip_accents(text):
    text = text.replace("đ", "d").replace("Đ", "D")
    text = "".join(c for c in unicodedata.normalize("NFD", text) if unicodedata.category(c) != "Mn")
    return re.sub(r"[^A-Za-z0-9]", "", text)


def name_part(word):
    w = strip_accents(word)
    return w[:1].upper() + w[1:].lower()


def org_part(org):
    # Keep the casing the admin typed ("QG", "HCMUT"); join words: "Quest Global" -> "QuestGlobal".
    return "".join(w[:1].upper() + w[1:] for w in (strip_accents(x) for x in org.split()) if w)


def github_user(link):
    m = re.fullmatch(r"(?:https?://)?(?:www\.)?(?:github\.com/)?@?([A-Za-z0-9](?:[A-Za-z0-9-]{0,38}))/?",
                     link.strip())
    if not m:
        fail(f"Link GitHub không hợp lệ: '{link}'. Ví dụ đúng: https://github.com/KNguyen260404")
    return m.group(1)


def main():
    link = os.environ["GITHUB_LINK"]
    full_name = " ".join(os.environ["FULL_NAME"].split())
    org_raw = os.environ["ORGANIZATION"]
    template = os.environ.get("TEMPLATE_BRANCH", "NguyenVo_QG")

    user = github_user(link)
    words = full_name.split()
    if len(words) < 2:
        fail(f"Cần nhập đủ họ và tên (ít nhất 2 chữ), nhận được: '{full_name}'")
    given, family = name_part(words[-1]), name_part(words[0])
    org = org_part(org_raw)
    if not (given and family and org):
        fail("Tên, họ hoặc tổ chức rỗng sau khi bỏ dấu và ký tự đặc biệt")
    branch = f"{given}{family}_{org}"
    print(f"Branch name: {branch}")

    if git("ls-remote", "--exit-code", "--heads", "origin", branch, check=False).returncode == 0:
        fail(f"Nhánh '{branch}' đã tồn tại, không tạo lại.")

    git("fetch", "origin", template)
    folders = [d for d in git("ls-tree", "-d", "--name-only", "FETCH_HEAD").stdout.split()
               if not d.startswith(".")]

    git("checkout", "-b", branch, "origin/main")
    with open("README.md", "w", encoding="utf-8", newline="\n") as f:
        f.write(f"# Welcome {branch}!!\n")
    for d in folders:
        os.makedirs(d, exist_ok=True)
        open(os.path.join(d, ".gitkeep"), "w").close()
    git("add", "-A")
    git("commit", "-m", f"Add member {full_name} ({org_raw.strip()})\n\n"
                        f"GitHub: https://github.com/{user}\nBranch: {branch}")
    git("push", "origin", branch)

    with open(os.environ.get("GITHUB_OUTPUT", os.devnull), "a", encoding="utf-8") as f:
        f.write(f"branch={branch}\nuser={user}\n")
    print(f"Created branch {branch} with folders: {', '.join(folders)}")


if __name__ == "__main__":
    main()
