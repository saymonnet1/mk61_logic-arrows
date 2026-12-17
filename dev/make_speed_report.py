#!/usr/bin/env python3
"""Собрать SPEED.md из speed_measurements.json."""

import json
import os
import sys
from decimal import Decimal

HERE = os.path.dirname(os.path.abspath(__file__))
JSON_PATH = os.path.join(HERE, "speed_measurements.json")
OUT_PATH = os.path.join(HERE, "SPEED.md")

TPS_VALUES = [500, 1000, 5000, 10000, 50000]
CATEGORY_TITLES = {
    "ввод/стек": "Ввод и стек",
    "арифметика": "Арифметика",
    "логарифмы": "Логарифмы и степени",
    "тригонометрия": "Тригонометрия",
    "K-функции": "K-функции",
    "регистры": "Регистры",
}
CATEGORY_ORDER = [
    "ввод/стек",
    "арифметика",
    "логарифмы",
    "тригонометрия",
    "K-функции",
    "регистры",
]
TARGET_NAMES = [
    "digit_5",
    "add",
    "sqrt",
    "ln_2",
    "pow_2_3",
    "sin_0.5",
    "K_abs",
    "K_rnd",
]


def fmt_int(value):
    return f"{value:,}".replace(",", " ")


def fmt_ms(ticks, tps):
    ms = ticks * 1000.0 / tps
    if ms >= 1000:
        return fmt_int(round(ms))
    if ms >= 100:
        return f"{ms:.1f}"
    if ms >= 10:
        return f"{ms:.2f}"
    return f"{ms:.3f}"


def fmt_seconds(ticks, tps):
    seconds = ticks / tps
    if seconds >= 100:
        return f"{seconds:.0f}"
    if seconds >= 10:
        return f"{seconds:.1f}"
    return f"{seconds:.2f}"


def fmt_duration(ticks, tps):
    """Человекочитаемая длительность: мс для < 1 с, иначе секунды."""
    seconds = ticks / tps
    if seconds < 1:
        ms = seconds * 1000
        if ms >= 100:
            return f"{ms:.0f} мс"
        if ms >= 10:
            return f"{ms:.1f} мс"
        return f"{ms:.2f} мс"
    if seconds < 10:
        return f"{seconds:.2f} с"
    if seconds < 100:
        return f"{seconds:.1f} с"
    return f"{seconds:.0f} с"


def fmt_seq(keys):
    if not keys:
        return "—"
    out = []
    for ch in keys:
        if ch == "\n":
            out.append("Enter")
        elif ch == "f":
            out.append("F")
        elif ch == "k":
            out.append("K")
        else:
            out.append(ch)
    return " ".join(out)


def md_cell(text):
    """Экранировать вертикальную черту внутри ячейки Markdown-таблицы."""
    return str(text).replace("|", "\\|")


def code_or_dash(text):
    return "—" if text == "—" else f"`{text}`"


def short_number(text):
    if text is None:
        return None
    try:
        value = Decimal(text)
    except Exception:
        return text
    if value == 0:
        return "0"
    text = format(value, "f")
    if "." in text:
        text = text.rstrip("0").rstrip(".")
    return text or "0"


def plural_ticks(count):
    count = abs(count)
    if count % 10 == 1 and count % 100 != 11:
        return "тик"
    if 2 <= count % 10 <= 4 and not 12 <= count % 100 <= 14:
        return "тика"
    return "тиков"


def result_text(row):
    if row.get("error"):
        return "ошибка"
    name = row["name"]
    if name.startswith("prefix_"):
        return "—"
    if name == "angle":
        modes = {0: "Р", 1: "ГРД", 2: "Г"}
        return "режим " + modes.get(row.get("angle_mode", 0), "?")
    x = short_number(row.get("x"))
    if x is None:
        return "BCD"
    return f"X={x}"


def tick_table(rows):
    lines = [
        "| Команда | Клавиши | Подготовка | CPU-тиков | Результат |",
        "|---|---|---|---:|---|",
    ]
    for row in rows:
        lines.append(
            "| {note} | {keys} | {setup} | {ticks} | {result} |".format(
                note=md_cell(row["note"]),
                keys=code_or_dash(fmt_seq(row["keys"])),
                setup=code_or_dash(fmt_seq(row["setup"])),
                ticks=fmt_int(row["ticks"]),
                result=md_cell(result_text(row)),
            )
        )
    return lines


def time_table(rows):
    header = ["Команда", "CPU-тиков"]
    header += [f"{fmt_int(tps)} TPS" for tps in TPS_VALUES]
    lines = [
        "| " + " | ".join(header) + " |",
        "|---|---:|" + "---:|" * len(TPS_VALUES),
    ]
    for row in rows:
        cells = [md_cell(row["note"]), fmt_int(row["ticks"])]
        for tps in TPS_VALUES:
            cells.append(fmt_ms(row["ticks"], tps))
        lines.append("| " + " | ".join(cells) + " |")
    return lines


def main():
    with open(JSON_PATH, encoding="utf-8") as f:
        data = json.load(f)
    rows = data["results"]
    by_name = {row["name"]: row for row in rows}

    by_category = {}
    for row in rows:
        by_category.setdefault(row["category"], []).append(row)

    prefixes = [row for row in rows if row["name"].startswith("prefix_")]
    full = [row for row in rows if not row["name"].startswith("prefix_")]
    fastest = min(full, key=lambda row: row["ticks"])
    slowest = max(full, key=lambda row: row["ticks"])

    lines = []
    lines += [
        "# SPEED — скорость выполнения команд МК-61",
        "",
        "Измерение стоимости интерактивных команд эмулятора МК-61 "
        "в тиках процессора v2 и оценка времени при разных TPS.",
        "",
        f"Дата измерений: {data.get('measured_at', '—')}.",
        "",
        "## Кратко",
        "",
        f"- Измерено строк: **{len(rows)}** в {len(by_category)} категориях "
        "(включая два префикса и переключатель режима).",
        "- Единица стоимости — **тик процессора v2**, то есть одна инструкция "
        "CPU v2.",
        "- TPS — число таких тиков в секунду. В Python-эмуляторе это параметр "
        "`speed` и показываемый `tps`.",
        "- В таблицах время указано в **миллисекундах**; "
        "`t_мс = 1000 × CPU-тиков / TPS`. Обратная величина: "
        "`команд/с = TPS / CPU-тиков`.",
        "- Самые быстрые служебные нажатия: "
        + ", ".join(
            f"{row['name'].removeprefix('prefix_')} — "
            f"{fmt_int(row['ticks'])} {plural_ticks(row['ticks'])}"
            for row in sorted(prefixes, key=lambda r: r["ticks"])
        )
        + ".",
        f"- Самая быстрая команда: **{fastest['note']}** — "
        f"{fmt_int(fastest['ticks'])} {plural_ticks(fastest['ticks'])}. "
        f"Самая медленная: **{slowest['note']}** — "
        f"{fmt_int(slowest['ticks'])} {plural_ticks(slowest['ticks'])} "
        f"(разброс примерно в {slowest['ticks'] / fastest['ticks']:.0f} раз).",
        "",
        "При **500 TPS** (скорость Python-эмулятора по умолчанию): "
        f"ввод цифры — {fmt_duration(by_name['digit_5']['ticks'], 500)}, "
        f"сложение — {fmt_duration(by_name['add']['ticks'], 500)}, "
        f"`√` — {fmt_duration(by_name['sqrt']['ticks'], 500)}, "
        f"`sin(0.5)` — {fmt_duration(by_name['sin_0.5']['ticks'], 500)}.",
        "",
        "При **50 000 TPS** (как в headless-тестах): "
        f"ввод цифры — {fmt_duration(by_name['digit_5']['ticks'], 50000)}, "
        f"сложение — {fmt_duration(by_name['add']['ticks'], 50000)}, "
        f"`√` — {fmt_duration(by_name['sqrt']['ticks'], 50000)}, "
        f"`sin(0.5)` — {fmt_duration(by_name['sin_0.5']['ticks'], 50000)}.",
        "",
        "Иными словами, при 500 TPS программа МК-61 непригодна для "
        "интерактивной работы даже на простых командах, а тяжёлая "
        "тригонометрия остаётся медленной и при десятках тысяч TPS. "
        "Подробности и полные таблицы — ниже.",
        "",
        "## Методика",
        "",
        "Измерения выполнены на внешнем Python-эмуляторе v2 "
        "в headless-режиме, с загруженным `legacy/mk61.asm` (сборка "
        "`src/build_mk61.py`).",
        "",
        "Для каждой строки таблицы:",
        "",
        "1. Эмулятор загружается заново и доводится до ожидания клавиши.",
        "2. При необходимости выполняется подготовка: ввод операндов, "
        "`Enter`, установка режима углов и т. п.",
        "3. В очередь клавиатуры без задержки подаётся измеряемая "
        "последовательность.",
        "4. Считается число инструкций CPU v2 от инструкции, прочитавшей "
        "первый ключ последовательности, до возврата главного цикла к "
        "ожиданию следующего ключа.",
        "",
        "В измеренное время входит обработка всех ключей команды, включая "
        "префиксы `F`/`K`, и обновление вывода в терминал (функция `display`) "
        "после неё. "
        "Время подготовки операндов **не входит**; оно показано в колонке "
        "«Подготовка» и может быть оценено по отдельным строкам `digit_*`, "
        "`enter` и т. п.",
        "",
        "Ключи подаются без пауз, поэтому это минимальная стоимость "
        "обработки. При ручном вводе между нажатиями добавляется время "
        "ожидания главного цикла. Главный цикл опрашивает клавиатуру "
        "каждые 3 инструкции CPU (`ld a,0x3E; test a; jz`), поэтому "
        "задержка обнаружения клавиши составляет примерно `3 / TPS` секунд "
        "(6 мс при 500 TPS, 0,06 мс при 50 000 TPS).",
        "",
        "Измеренные тики детерминированы. Погрешность измерения — "
        "порядка одной инструкции на границах интервала. Стоимость может "
        "зависеть от конкретных операндов: в арифметике, делении, цепной "
        "дроби и K-преобразованиях число итераций меняется. В таблицах "
        "указаны конкретные входы; для других значений время может "
        "отличаться.",
        "",
        "### Важно о TPS",
        "",
        "- В Python-эмуляторе TPS — это число **инструкций CPU v2 в секунду**. "
        "Один тик = одна инструкция.",
        "- В клиенте Logic Arrows скорость слайдера задаёт частоту обновлений "
        "стрелочной симуляции: уровни 3, 12, 60, 300, 1200 и 6000 "
        "обновлений/с (при 60 fps). Это не обязательно то же самое, что "
        "TPS инструкций CPU v2.",
        "- Если под TPS понимается частота обновлений Logic Arrows, для "
        "перевода нужно знать, сколько игровых обновлений приходится на "
        "одну инструкцию CPU v2 в конкретной схеме компьютера. Этот "
        "коэффициент в данном отчёте не измерялся. В таблицах ниже TPS — "
        "именно инструкции CPU v2 в секунду.",
        "- Указанный TPS — целевой. Фактическая скорость Python-эмулятора "
        "не может превышать производительность Python на вашем хосте.",
        "- В текущей сборке `legacy/mk61.asm` нет директивы `.set_speed`, поэтому "
        "Python-эмулятор использует своё значение по умолчанию (500 TPS), "
        "пока скорость не изменят вручную (`Ctrl +`/`Ctrl -`) или директивой "
        "`.set_speed`.",
        "",
        "## Стоимость команд и время при разных TPS",
        "",
        "В каждой категории сначала приведена стоимость в CPU-тиках, затем "
        "время в миллисекундах при TPS = 500, 1 000, 5 000, 10 000 и 50 000.",
        "",
    ]

    for category in CATEGORY_ORDER:
        if category not in by_category:
            continue
        category_rows = by_category[category]
        lines += [f"### {CATEGORY_TITLES.get(category, category)}", ""]
        lines += tick_table(category_rows)
        lines += ["", "**Время при разных TPS, мс:**", ""]
        lines += time_table(category_rows)
        lines.append("")
        if category == "K-функции":
            lines += [
                "Для битовых K-функций (`Kинв`, `K∧`, `K∨`, `K⊕`) результат "
                "может содержать BCD-цифры A–F; в колонке «Результат» такие "
                "случаи помечены как `BCD`. Если BCD-шаблон состоит только "
                "из цифр, он показывается как `X=...`; это не арифметическое "
                "значение, а расшифровка шаблона.",
                "",
            ]

    lines += [
        "## Какой TPS нужен для целевой задержки",
        "",
        "Требуемый TPS = CPU-тиков / целевая задержка в секундах. "
        "В таблице — целевые значения; фактическая скорость Python-эмулятора "
        "может быть ниже.",
        "",
        "| Команда | CPU-тиков | TPS для 100 мс | TPS для 1 с |",
        "|---|---:|---:|---:|",
    ]
    for name in TARGET_NAMES:
        row = by_name[name]
        lines.append(
            f"| {md_cell(row['note'])} | {fmt_int(row['ticks'])} | "
            f"{fmt_int(row['ticks'] * 10)} | {fmt_int(row['ticks'])} |"
        )

    lines += [
        "",
        "Например, для `sin(0.5)` за 100 мс требуется около "
        f"{fmt_int(by_name['sin_0.5']['ticks'] * 10)} TPS, за 1 с — около "
        f"{fmt_int(by_name['sin_0.5']['ticks'])} TPS.",
        "",
        "На машине, где выполнялись измерения, headless-прогон `sin(0.5)` "
        "занял около 2.94 с на 449 768 инструкций, то есть примерно "
        "153 тыс. инструкций/с. Поэтому целевые 449 768 TPS для секундного "
        "выполнения `sin` на этом хосте недостижимы, а 50 000 TPS — "
        "достижимы. Это ориентир для Python-эмулятора; скорость Logic Arrows "
        "определяется отдельно.",
        "",
        "## Если TPS — это скорость Logic Arrows",
        "",
        "В исследованном клиенте Logic Arrows скорость слайдера задаёт "
        "обновления стрелочной симуляции: 3, 12, 60, 300, 1200 и 6000 "
        "обновлений/с. Если **предположить**, что одно игровое обновление "
        "равно одной инструкции CPU v2, то при максимальных 6000 "
        "обновлениях/с получится:",
        "",
        "| Команда | Время при 6000 обновлений/с, мс |",
        "|---|---:|",
    ]
    for name in ["digit_5", "add", "sqrt", "sin_0.5"]:
        row = by_name[name]
        lines.append(
            f"| {md_cell(row['note'])} | {fmt_ms(row['ticks'], 6000)} |"
        )
    lines += [
        "",
        "Это именно оценка при допущении 1:1. В реальной схеме компьютера "
        "одна инструкция CPU v2 может занимать несколько игровых обновлений; "
        "тогда времена будут больше во столько же раз. Для точной оценки "
        "нужно измерить коэффициент «игровых обновлений на инструкцию CPU v2» "
        "для конкретной схемы.",
        "",
        "## Ограничения",
        "",
        "- Измерены **интерактивные** команды с клавиатуры. В режиме "
        "программы `display` вызывается не после каждого шага, а после "
        "возврата управления, поэтому стоимость шага программы может быть "
        "меньше; она в этом отчёте отдельно не измерялась.",
        "- Время подготовки операндов не включено в стоимость команды.",
        "- Клавиши подавались без задержки; при ручном вводе добавляется "
        "время простоя между нажатиями.",
        "- Фактический TPS Python-эмулятора зависит от хоста. При больших "
        "целевых TPS он может быть ниже заданного.",
        "- TPS инструкций CPU v2 и TPS обновлений Logic Arrows — разные "
        "величины; для перевода нужен коэффициент для конкретной схемы.",
        "",
        "## Повторить измерение",
        "",
        "```bash",
        "cd <каталог репозитория>",
        "python3 measure_speed.py",
        "python3 make_speed_report.py",
        "```",
        "",
        "Для повторения измерений нужны внешний Python-эмулятор и headless-обвязка.",
        "",
        "`measure_speed.py` пишет `speed_measurements.json`, "
        "`make_speed_report.py` собирает этот файл.",
        "",
    ]

    with open(OUT_PATH, "w", encoding="utf-8") as f:
        f.write("\n".join(lines))
    print(f"written {OUT_PATH} ({len(lines)} lines)")


if __name__ == "__main__":
    main()
