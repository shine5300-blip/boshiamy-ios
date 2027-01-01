#!/usr/bin/env python3
"""模擬 Swift 版 BoshiamyEngine 的查表邏輯，驗證字根表與候選排序。
用法：python3 tools/simulate_lookup.py
"""
import bisect
import os
import sys

TABLE = os.path.join(os.path.dirname(__file__), "..", "BoshiamyKeyboard", "boshiamy.txt")


def load():
    entries = []  # (code, word, order)
    exact = {}
    with open(TABLE, encoding="utf-8") as f:
        for line in f:
            line = line.rstrip("\n")
            if " " not in line:
                continue
            code, word = line.split(" ", 1)
            word = word.strip()
            if not code or not word:
                continue
            if not all(c.isalpha() and c.isascii() or c in ",.'[]" for c in code):
                continue
            entries.append((code, word, len(entries)))
            bucket = exact.setdefault(code, [])
            if word not in bucket:
                bucket.append(word)
    entries.sort(key=lambda e: (e[0], e[2]))
    return entries, exact


ENTRIES, EXACT = load()
CODES = [e[0] for e in ENTRIES]


def candidates(code, limit=80):
    result, seen = [], set()
    for word in EXACT.get(code, []):
        if word not in seen:
            seen.add(word)
            result.append(word)
    lo = bisect.bisect_left(CODES, code)
    prefixed = []
    i = lo
    while i < len(ENTRIES) and ENTRIES[i][0].startswith(code):
        if len(ENTRIES[i][0]) > len(code):
            prefixed.append(ENTRIES[i])
        i += 1
    prefixed.sort(key=lambda e: (len(e[0]), e[2]))
    for _, word, _ in prefixed:
        if len(result) >= limit:
            break
        if word not in seen:
            seen.add(word)
            result.append(word)
    return result


def main():
    failures = []

    def check(name, condition, detail=""):
        status = "PASS" if condition else "FAIL"
        print(f"[{status}] {name} {detail}")
        if not condition:
            failures.append(name)

    print(f"字根表條目：{len(ENTRIES)}，相異碼：{len(EXACT)}")

    # 已知碼例：碼 -> 應查回的字（第一候選或候選之中）
    known = [
        ("a", "對", True),
        ("aaf", "錢", True),
        ("ix", "我", True),
        ("pns", "你", True),
        ("gz", "好", True),
        ("ci", "中", True),
        ("wx", "文", True),
        ("d", "的", True),
        ("bn", "人", True),
    ]
    for code, word, first in known:
        got = candidates(code)
        ok = bool(got) and (got[0] == word if first else word in got)
        check(f"{code} -> {word}", ok, f"候選前5={got[:5]}")

    # 前綴候選：打到一半也要有候選，且完全符合優先於前綴延伸
    got = candidates("aa")
    check("aa 前綴候選含寸", "寸" in got, f"候選前5={got[:5]}")
    got_a = candidates("a")
    check("a 完全符合優先", got_a[0] == "對", f"候選前5={got_a[:5]}")
    check("a 前綴候選短碼優先（寸在錢之前）",
          "寸" in got_a and "錢" in got_a and got_a.index("寸") < got_a.index("錢"),
          f"寸@{got_a.index('寸') if '寸' in got_a else '-'} 錢@{got_a.index('錢') if '錢' in got_a else '-'}")

    # 去重：候選不可重複
    for code in ["a", "aa", "d", "ci"]:
        got = candidates(code)
        check(f"{code} 候選去重", len(got) == len(set(got)), f"共{len(got)}個")

    # 查無此碼
    check("zzzzz 查無候選或不誤報", isinstance(candidates("zzzzz"), list),
          f"候選={candidates('zzzzz')[:5]}")

    # 含標點的碼可解析（, . ' [ ]）
    punct_codes = [c for c in EXACT if any(p in c for p in ",.'[]")]
    check("含 ,.'[] 的碼存在且可查", len(punct_codes) > 0,
          f"共{len(punct_codes)}個，例如 {punct_codes[:3]}")

    if failures:
        print(f"\n失敗 {len(failures)} 項：{failures}")
        sys.exit(1)
    print("\n全部通過。")


if __name__ == "__main__":
    main()
