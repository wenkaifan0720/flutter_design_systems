#!/usr/bin/env python3
"""Writes packages/ui_core/lib/src/internal/phone_data.dart from libphonenumber.

    python3 tool/phone_data.py <file> <version>

<file> is resources/PhoneNumberMetadata.xml of https://github.com/google/libphonenumber at the tag of <version>, such as 9.0.46. Write the
test's examples anew with it: see tool/PhoneExamples.java.
"""

import pathlib
import re
import sys
import xml.etree.ElementTree as ElementTree

OUT = pathlib.Path(__file__).resolve().parent.parent / "packages/ui_core/lib/src/internal/phone_data.dart"

# A format for a number that isn't complete yet: the groups and the marks between them, without a digit of its own.
WHILE_TYPING = re.compile(r"[^$\d]*\$1[^$\d]*(\$\d[^$\d]*)*")
TYPES = ["fixedLine", "mobile", "pager", "tollFree", "premiumRate", "sharedCost", "personalNumber", "voip", "uan", "voicemail"]


def main():
    territories = ElementTree.parse(sys.argv[1]).getroot().find("territories")
    regions = [t for t in territories if t.get("id").isalpha()]
    lines = []
    for region in sorted(regions, key=lambda r: r.get("id")):
        code = region.get("countryCode")
        others = [r for r in regions if r.get("countryCode") == code and r is not region]
        lines.append(f"  '{region.get('id')}': r'''")
        lines.append(";".join(head(region, others)))
        lines += [";".join(written(f, region)) for f in region.iter("numberFormat")]
        lines[-1] += "''',"
    OUT.write_text(HEAD.format(version=sys.argv[2]) + "\n".join(lines) + "\n};\n")


def head(region, others):
    """The first line of a region, as the comment in HEAD has it."""
    home = plain(region.get("nationalPrefixForParsing")) or region.get("nationalPrefix", "")
    mine = dict.fromkeys(p for p in (pattern(region, t) for t in TYPES) if p)
    main = next((o for o in others if o.get("mainCountryForCode")), None)
    if main is not None:
        shared = {pattern(main, t) for t in TYPES}
    else:
        # What all the others have as well, such as the numbers that are free to call, says nothing.
        alike = [{pattern(o, t) for t in TYPES} for o in others if not o.get("leadingDigits")]
        shared = set.intersection(*alike) if alike else set()
    own = plain(region.get("leadingDigits"))
    if others and not own:
        own = "|".join(f"(?:{p})$" for p in mine if p not in shared)
    # The general pattern is a loose one. It won't do where a number can begin with what is dialled at home.
    loose = not re.match(home or "-", "8")
    return [
        region.get("countryCode"),
        "main" if others and region.get("mainCountryForCode") else "",
        ",".join(map(str, lengths(region))),
        home,
        region.get("nationalPrefixTransformRule", ""),
        "" if region.get("internationalPrefix") == "00" else plain(region.get("internationalPrefix")),
        own,
        pattern(region, "generalDesc") if loose else "|".join(mine),
    ]


def written(form, region):
    """The line of one way to write a number."""
    first = form.get("nationalPrefixFormattingRule", "")
    alone = re.fullmatch(r"\(?\$FG\)?", first) or not first
    free = form.get("nationalPrefixOptionalWhenFormatting") == "true" or "carrierCodeFormattingRule" in form.attrib
    national = form.findtext("format").strip()
    elsewhere = [f.text.strip() for f in form.findall("intlFormat")]
    abroad = (elsewhere or [national])[0]
    usable = WHILE_TYPING.fullmatch(national) and (free or not alone)
    return [
        form.get("pattern"),
        "-" if abroad == "NA" else abroad,
        "-" if not usable else "" if national == abroad else national,
        "_" if re.search("[- ]", first) else "",
        *(plain(d.text) for d in form.findall("leadingDigits")),
    ]


def pattern(region, kind):
    found = region.findtext(f"{kind}/nationalNumberPattern") or ""
    return "" if found.strip() == "NA" else plain(found)


def lengths(region):
    found = set()
    for kind in TYPES:
        given = region.find(f"{kind}/possibleLengths")
        if given is None or given.get("national") == "-1":
            continue
        for low, high, one in re.findall(r"\[(\d+)-(\d+)\]|(\d+)", given.get("national")):
            found |= set(range(int(low), int(high) + 1)) if low else {int(one)}
    return sorted(found)


def plain(expression):
    return re.sub(r"\s", "", expression or "")


HEAD = """// The phone numbers of each country: how they are written, how long they are and
// what is left out of them from abroad. Reduced from the metadata of
// libphonenumber {version} (Apache-2.0, see THIRD_PARTY_NOTICES) by
// tool/phone_data.py. Don't edit it by hand.

// A country has a line on its numbers, and then one for each way of writing them.
// Semicolons stand between the fields of a line.
//
// The first line has: the calling code; `main` for the country that a number is
// taken for where several share the code; the lengths a number can have; what a
// number begins with at home alone, and what stands for it abroad; what one dials
// for abroad, if it isn't 00; the numbers of this one of several countries, and
// those of all of them.
//
// Each other line has: the groups of digits; how they are written abroad and at
// home, where `-` is not at all and an empty one is as abroad; `_` for a space
// after the 0 at home; and the digits it is for, each time by one digit more,
// from the third on.

/// The lines of each country, by its code.
const Map<String, String> phoneData = {{
"""

if __name__ == "__main__":
    main()
