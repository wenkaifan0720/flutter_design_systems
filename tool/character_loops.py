#!/usr/bin/env python3
"""No loop in a package goes straight over the characters of a text: python3 tool/character_loops.py

  for (final letter in text.characters)              stops `flutter build web` in some apps
  for (final letter in text.characters.toList())     doesn't

dart2js 3.13 takes the iterator of Characters apart where it is used, and there misses what its moveNext([int count = 1])
counts by default: "The compiler crashed: RangeError (length): Only valid value is 0: 1". Whether it does depends on the rest of
the app, so the builds here may all pass. It lists each loop, also one over several lines or in a list, and exits 1.
"""
import pathlib
import re
import sys

# What stands in brackets, two deep, and what of Characters gives Characters again.
INSIDE = r'(?:[^()]|\((?:[^()]|\([^()]*\))*\))*'
AGAIN = r'(?:\.(?:take|skip|where|getRange|replace|to(?:Low|Upp)erCase)\w*\(' + INSIDE + r'\)\s*)*'
LOOP = re.compile(rf'\bfor\s*\({INSIDE}?\sin\s{INSIDE}?\.characters\s*{AGAIN}\)')

found = [f'{file}:{text.count(chr(10), 0, loop.start()) + 1}: {" ".join(loop[0].split())}'
         for file in sorted(pathlib.Path('packages').glob('*/lib/**/*.dart'))
         if '.characters' in (text := file.read_text(encoding='utf-8')) for loop in LOOP.finditer(text)]
print('\n'.join(found) or 'No loop goes straight over characters.')
if found:
    sys.exit('Write .characters.toList() in these. The head of tool/character_loops.py says why.')
