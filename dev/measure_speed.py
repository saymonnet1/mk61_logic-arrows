#!/usr/bin/env python3
"""Измерить число CPU-тиков на обработку команд МК-61.

TPS в Python-эмуляторе — это число инструкций процессора v2 в секунду.
Скрипт загружает legacy/mk61.asm, для каждой команды подготавливает состояние
стековой машины и считает инструкции CPU v2 от чтения первого ключа
команды до возврата главного цикла к ожиданию следующего ключа.

Результат пишется в speed_measurements.json.
"""

import json
import os
import sys
import time
from decimal import Decimal

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.dirname(HERE)
BASE = os.environ.get("MK61_EMU_BASE") or os.path.dirname(REPO)
sys.path.insert(0, BASE)

import headless_test  # noqa: E402  (настраивает headless-окружение)
from headless_test import HarnessEmulator  # noqa: E402

ASM_PATH = os.path.join(REPO, "legacy", "mk61.asm")
OUT_PATH = os.path.join(HERE, "speed_measurements.json")


class IdleStop(Exception):
    pass


class SpeedEmulator(HarnessEmulator):
    """Останавливает выполнение сразу после инструкции, обнаружившей простой."""

    def __init__(self, *args, **kwargs):
        super().__init__(*args, **kwargs)
        self.idle_pending = False
        self.first_pop_count = None

    def read(self, address):
        if self.idle_pending:
            raise IdleStop()

        if self.version == 1 and address == 0x3E:
            if self.key_queue:
                if self.first_pop_count is None:
                    self.first_pop_count = self.opers_count
                self.waiting_for_key = False
            else:
                # Даём инструкции чтения порта завершиться, а остановимся
                # на выборке следующей инструкции.
                self.idle_pending = True

        return super().read(address)


def run_until_idle(emu):
    try:
        while True:
            emu.update([], 1)
    except IdleStop:
        emu.idle_pending = False


def fresh_emulator():
    emu = SpeedEmulator(version=1)
    emu.filename = ASM_PATH
    emu.load()
    if emu.compilation_error:
        raise RuntimeError(emu.compilation_console)
    emu.speed = 50000
    emu.pause = False
    run_until_idle(emu)
    return emu


def run_keys(emu, keys):
    """Выполнить последовательность ключей и вернуть (тики, число ключей)."""
    emu.key_queue.extend(keys.encode("cp1251"))
    emu.first_pop_count = None
    run_until_idle(emu)
    ticks = emu.opers_count - emu.first_pop_count
    return ticks, len(keys)


def decode_number(raw):
    """Разобрать 6 байт числа МК-61; вернуть (строку или None, признак BCD)."""
    sign = -1 if raw[0] else 1
    exponent = raw[1] if raw[1] < 128 else raw[1] - 256
    digits = []
    valid_bcd = True
    for byte in raw[2:6]:
        for nibble in (byte >> 4, byte & 0x0F):
            if nibble > 9:
                valid_bcd = False
            digits.append(nibble)
    if not valid_bcd:
        return None
    text = "".join(str(d) for d in digits)
    return str(sign * Decimal(text) * (Decimal(10) ** (exponent - 7)))


def state_summary(emu):
    raw_x = emu.memory[2:8]
    raw_y = emu.memory[8:14]
    raw_x1 = emu.memory[26:32]
    return {
        "x_raw": list(raw_x),
        "x": decode_number(raw_x),
        "y": decode_number(raw_y),
        "x1": decode_number(raw_x1),
        "error": bool(emu.memory[52] & 0x04),
        "status": emu.memory[52],
        "angle_mode": emu.memory[53] & 0x03,
    }


# name, категория, подготовка, измеряемая команда, комментарий
TESTS = [
    # Ввод и стек
    ("digit_5", "ввод/стек", "", "5", "ввод одной цифры"),
    ("point", "ввод/стек", "5", ".", "ввод десятичной точки"),
    ("enter", "ввод/стек", "5", "\n", "Enter (В↑)"),
    ("neg", "ввод/стек", "5", "n", "смена знака /–/"),
    ("swap", "ввод/стек", "5\n6", "y", "обмен X и Y"),
    ("clear", "ввод/стек", "5", "c", "Cx"),
    ("pi", "ввод/стек", "", "f+", "F+π"),
    ("lstx", "ввод/стек", "5", "f\n", "F+Enter (LSTx)"),
    ("square", "ввод/стек", "3", "f*", "F+x²"),
    ("inverse", "ввод/стек", "4", "f/", "F+1/x"),
    ("sqrt", "ввод/стек", "2", "f-", "F+√"),
    ("prefix_F", "ввод/стек", "", "f", "нажатие только префикса F"),
    ("prefix_K", "ввод/стек", "", "k", "нажатие только префикса K"),
    ("angle", "ввод/стек", "", "a", "переключатель Р-ГРД-Г"),

    # Арифметика
    ("add", "арифметика", "2\n3", "+", "2 + 3"),
    ("sub", "арифметика", "5\n3", "-", "5 − 3"),
    ("mul", "арифметика", "2\n3", "*", "2 × 3"),
    ("div", "арифметика", "7\n2", "/", "7 ÷ 2"),

    # Логарифмы, экспоненты, степень
    ("ln_2", "логарифмы", "2", "f3", "ln 2"),
    ("lg_100", "логарифмы", "100", "f2", "lg 100"),
    ("exp_1", "логарифмы", "1", "f1", "e^1"),
    ("pow10_0.5", "логарифмы", ".5", "f0", "10^0.5"),
    ("pow_2_3", "логарифмы", "2\n3", "fy", "2^3"),

    # Тригонометрия
    ("sin_0.5", "тригонометрия", "a.5", "f7", "sin 0.5 (RAD)"),
    ("cos_0.5", "тригонометрия", "a.5", "f8", "cos 0.5 (RAD)"),
    ("tan_0.5", "тригонометрия", "a.5", "f9", "tg 0.5 (RAD)"),
    ("asin_0.5", "тригонометрия", "a.5", "f4", "asin 0.5 (RAD)"),
    ("acos_0.5", "тригонометрия", "a.5", "f5", "acos 0.5 (RAD)"),
    ("atan_1", "тригонометрия", "a1", "f6", "atan 1 (RAD)"),
    ("sin_deg_30", "тригонометрия", "30", "f7", "sin 30° (DEG)"),
    ("asin_deg_0.5", "тригонометрия", ".5", "f4", "asin 0.5 (DEG)"),
    ("tan_deg_90_error", "тригонометрия", "90", "f9", "tg 90° (DEG, ошибка)"),

    # K-функции
    ("K_abs", "K-функции", "3", "k4", "K|x|"),
    ("K_sign", "K-функции", "3", "k5", "Kзн"),
    ("K_int", "K-функции", "12.34", "k7", "K[x]"),
    ("K_frac", "K-функции", "12.34", "k8", "K{x}"),
    ("K_max", "K-функции", "3\n5", "k9", "Kmax"),
    ("K_and", "K-функции", "12\n10", "k.", "K∧"),
    ("K_or", "K-функции", "12\n10", "kn", "K∨"),
    ("K_xor", "K-функции", "12\n10", "ke", "K⊕"),
    ("K_not", "K-функции", "12", "kc", "Kинв"),
    ("K_rnd", "K-функции", "", "k\n", "KСЧ (K+Enter)"),
    ("K_gm", "K-функции", "1.2345", "k6", "KГ→М"),
    ("K_mg", "K-функции", "1.30", "k+", "KМ→Г"),
    ("K_chm", "K-функции", "1.2345", "k3", "KЧ→М"),
    ("K_mch", "K-функции", "0.30", "ky", "KМ→Ч"),
    ("K_nop", "K-функции", "3", "k1", "K1 (пустая операция)"),

    # Регистры
    ("store_direct", "регистры", "5", "x1", "x→П R1"),
    ("recall_direct", "регистры", "5x1c", "p1", "П→x R1"),
]


def main():
    results = []
    started = time.time()
    for index, (name, category, setup, keys, note) in enumerate(TESTS, 1):
        t0 = time.time()
        emu = fresh_emulator()
        if setup:
            run_keys(emu, setup)
        ticks, key_count = run_keys(emu, keys)
        summary = state_summary(emu)
        summary.update({
            "name": name,
            "category": category,
            "setup": setup,
            "keys": keys,
            "note": note,
            "ticks": ticks,
            "key_count": key_count,
        })
        results.append(summary)
        print(
            f"[{index:02d}/{len(TESTS)}] {name:18s} {ticks:8d} тиков "
            f"({time.time() - t0:.2f} с, ошибка={summary['error']})",
            flush=True,
        )

    payload = {
        "measured_at": time.strftime("%Y-%m-%d %H:%M:%S"),
        "asm": os.path.basename(ASM_PATH),
        "trust": "Число инструкций CPU v2; 1 TPS = 1 инструкция/с.",
        "results": results,
    }
    with open(OUT_PATH, "w", encoding="utf-8") as f:
        json.dump(payload, f, ensure_ascii=False, indent=2)
    print(f"Готово за {time.time() - started:.1f} с: {OUT_PATH}", flush=True)


if __name__ == "__main__":
    main()
