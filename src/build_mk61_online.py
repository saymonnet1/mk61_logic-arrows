#!/usr/bin/env python3
"""Собрать mk61_online.asm — вариант для онлайн-компилятора Chubrik v2.

Отличия от mk61.asm:
- удалены директивы .set_terminal_w/.set_terminal_h/.set_speed (их нет в
  онлайн-компиляторе);
- .bank N заменены на .bank MK61_BANK_N: онлайн-компилятор требует имя банка;
- пропущенные номера банков заполнены банками из 128 нулевых байт, чтобы
  сохранить исходную нумерацию банков (включая банк стека 146).
"""

import os
import re

import build_mk61

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
OUT_PATH = os.path.join(ROOT, "legacy", "mk61_online.asm")

BANK_RE = re.compile(r"^\s*\.bank\s+(\d+)\b")
UNSUPPORTED_RE = re.compile(r"^\s*\.(set_terminal_w|set_terminal_h|set_speed)\b")


def main():
    os.makedirs(os.path.dirname(OUT_PATH), exist_ok=True)
    parts = [
        "; МК-61 для Logic Arrows v2: вариант для онлайн-компилятора\n",
        "; Input: Assembly · Chubrik v2; Output: Diskette · Chubrik v2 · 32 KB\n",
        "; Отличия от mk61.asm: удалены .set_terminal_w/h, .bank переименованы,\n",
        "; пропущенные банки заполнены нулями для сохранения нумерации.\n",
        build_mk61.read("common.asm"),
        build_mk61.read("main.asm"),
    ]
    parts.extend(build_mk61.read(name) for name in build_mk61.MODULES)
    source = "\n".join(parts)

    out_lines = []
    prev_bank = 0
    for line in source.splitlines():
        match = BANK_RE.match(line)
        if match:
            bank = int(match.group(1))
            if bank < prev_bank:
                raise ValueError(f"banks are not in ascending order: {prev_bank} -> {bank}")
            for gap in range(prev_bank + 1, bank):
                out_lines.append(f".bank MK61_BANK_{gap}")
                out_lines.append(f"MK61_DUMMY_{gap} db " + ",".join(["0"] * 128))
            out_lines.append(f".bank MK61_BANK_{bank}")
            prev_bank = bank
            continue
        if UNSUPPORTED_RE.match(line):
            continue
        out_lines.append(line)

    with open(OUT_PATH, "w", encoding="utf-8") as f:
        f.write("\n".join(out_lines) + "\n")
    print(f"written {OUT_PATH} ({len(out_lines)} lines, last bank {prev_bank})")


if __name__ == "__main__":
    main()
