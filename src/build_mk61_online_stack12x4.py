#!/usr/bin/env python3
"""Собрать mk61_online_stack12x4.asm — 12×4-вариант для онлайн-компилятора.

Отличия от mk61_online.asm:
- display.asm заменён на display12.asm, print_number.asm — на print_number12.asm,
  print_entry1.asm — на print_entry12.asm;
- добавлены display4.asm, print_scientific12.asm и print_entry_compact.asm
  (банки 194–197) для вывода стека X/Y/Z/T четырьмя строками;
- удалены директивы размера терминала (как и в остальных онлайн-вариантах).
"""

import os
import re

import build_mk61

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
OUT_PATH = os.path.join(ROOT, "mk61_online_stack12x4.asm")

BANK_RE = re.compile(r"^\s*\.bank\s+(\d+)\b")
UNSUPPORTED_RE = re.compile(r"^\s*\.(set_terminal_w|set_terminal_h|set_speed)\b")


def main():
    modules = list(build_mk61.MODULES)
    modules[modules.index("display.asm")] = "display12.asm"
    modules[modules.index("print_number.asm")] = "print_number12.asm"
    modules[modules.index("print_entry1.asm")] = "print_entry12.asm"
    modules.append("display4.asm")
    modules.append("print_scientific12.asm")
    modules.append("print_entry_compact.asm")
    modules.append("display_prg12.asm")
    modules.append("display_prg12_helpers.asm")

    parts = [
        "; МК-61 для Logic Arrows v2: 12×4-вариант для онлайн-компилятора\n",
        "; Input: Assembly · Chubrik v2; Output: Diskette · Chubrik v2 · 32 KB\n",
        "; Отличия от mk61_online.asm: вывод X/Y/Z/T на терминал 12×4 (без X=).\n",
        build_mk61.read("common.asm"),
        build_mk61.read("main.asm"),
    ]
    parts.extend(build_mk61.read(name) for name in modules)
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

    os.makedirs(os.path.dirname(OUT_PATH), exist_ok=True)
    with open(OUT_PATH, "w", encoding="utf-8") as f:
        f.write("\n".join(out_lines) + "\n")
    print(f"written {OUT_PATH} ({len(out_lines)} lines, last bank {prev_bank})")


if __name__ == "__main__":
    main()
