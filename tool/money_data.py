#!/usr/bin/env python3
"""Writes packages/ui_core/lib/src/internal/money_data.dart from Unicode CLDR.

    python3 tool/money_data.py <folder>

<folder> holds, from https://github.com/unicode-org/cldr-json at a release's tag, currencyData.json of cldr-core/supplemental, and for each
language <language>.currencies.json and <language>.numbers.json of cldr-numbers-full/main.
"""

import json
import pathlib
import re
import sys

RELEASE = "49.1"
ROOT = pathlib.Path(__file__).resolve().parent.parent
TEXTS = ROOT / "packages/ui_core/lib/src/internal/localizations_data.dart"
OUT = ROOT / "packages/ui_core/lib/src/internal/money_data.dart"


def main():
    folder = pathlib.Path(sys.argv[1])

    def read(name):
        return json.loads((folder / name).read_text())

    money = read("currencyData.json")["supplemental"]["currencyData"]
    codes = sorted({
        code
        for uses in money["region"].values()
        for use in uses
        for code, when in use.items()
        if "_to" not in when and when.get("_tender") != "false"
    })
    whole = [c for c in codes if money["fractions"].get(c, {}).get("_digits") == "0"]
    languages = re.findall(r"^  '(\w+)': RawLocaleData\(", TEXTS.read_text(), re.M)
    lines = []
    for language in languages:
        name = {"zh_TW": "zh-Hant"}.get(language, language.replace("_", "-"))
        numbers = read(f"{name}.numbers.json")["main"][name]["numbers"]
        formats = numbers["currencyFormats-numberSystem-latn"]
        signs = read(f"{name}.currencies.json")["main"][name]["numbers"]["currencies"]

        def pattern(key):
            return ";".join(re.sub(r"[#0,.]+", "0", part) for part in formats[key].split(";"))

        lines.append(f"  {quoted(language)}: (")
        lines.append(f"    sign: {quoted(pattern('standard'))},")
        lines.append(f"    letters: {quoted(pattern('standard-alphaNextToNumber'))},")
        found = {c: signs[c]["symbol"] for c in codes if signs.get(c, {}).get("symbol", c) != c}
        lines.append("    signs: {" + ", ".join(f"{quoted(c)}: {quoted(s)}" for c, s in found.items()) + "},")
        lines.append("  ),")
    codes_of = ", ".join(quoted(c) for c in whole)
    all_codes = ", ".join(quoted(c) for c in codes)
    table = "\n".join(lines)
    OUT.write_text(f"{HEAD}const Set<String> moneyWithoutDecimals = {{{codes_of}}};\n\n{ALL}{{{all_codes}}};\n\n{TABLE}{table}\n}};\n")


def quoted(text):
    def one(c):
        if c in "\\'$":
            return "\\" + c
        return c if c.isprintable() else "\\u{%X}" % ord(c)

    return "'" + "".join(map(one, text)) + "'"


HEAD = f"""// How each language writes an amount of money: the sign of the currency and its
// place. From Unicode CLDR {RELEASE} (Unicode-3.0, see THIRD_PARTY_NOTICES), by
// tool/money_data.py. Don't edit it by hand.

/// Where the sign stands and which one. In a pattern `0` is the number and `¤`
/// the sign; after a `;` comes the pattern of an amount below zero, where it isn't
/// a minus before the other.
typedef MoneyFormat = ({{
  /// The pattern with a sign next to the number, such as `€`.
  String sign,

  /// The pattern with a letter next to the number, such as in `CHF`.
  String letters,

  /// The signs by currency. One that isn't here is written as its code.
  Map<String, String> signs,
}});

/// The currencies whose decimals people leave out. Some have them by ISO 4217.
"""

ALL = """/// The currencies in use, by their ISO 4217 codes.
const Set<String> moneyCurrencies = """

TABLE = """/// The format of each language of RawWidgetsLocalizations.
const Map<String, MoneyFormat> moneyFormats = {
"""

if __name__ == "__main__":
    main()
