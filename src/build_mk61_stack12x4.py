#!/usr/bin/env python3
"""Собрать mk61_stack12x4.asm — вариант с выводом стека на терминал 12×4.

В отличие от mk61.asm, display.asm заменён на display12.asm, print_number.asm —
на print_number12.asm, print_entry1.asm — на print_entry12.asm; добавлены
display4.asm, print_scientific12.asm и print_entry_compact.asm (банки 194–197).
Стек X/Y/Z/T выводится четырьмя строками на терминал 12×4, без «X=».
"""

import os

import build_mk61

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
OUT_PATH = os.path.join(ROOT, "mk61_stack12x4.asm")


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
        "; МК-61 для Logic Arrows v2: вариант со стеком X/Y/Z/T на терминале 12×4\n",
        ".set_terminal_w 12\n",
        ".set_terminal_h 4\n",
        build_mk61.read("common.asm"),
        build_mk61.read("main.asm"),
    ]
    parts.extend(build_mk61.read(name) for name in modules)
    source = "\n".join(parts)
    os.makedirs(os.path.dirname(OUT_PATH), exist_ok=True)
    with open(OUT_PATH, "w", encoding="utf-8") as f:
        f.write(source)
    print(f"written {OUT_PATH} ({len(source)} bytes)")


if __name__ == "__main__":
    main()
