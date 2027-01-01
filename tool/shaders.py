"""Every function in the packages' shaders returns at its end alone, and no loop that reads a picture ends early.

  python3 tool/shaders.py

Flutter's compiler writes every function out where it is called. A return before the end of one becomes a loop of one
round about all that follows it there, and a break makes a loop without a count. On Windows Flutter draws through
Direct3D, whose compiler tries to unroll such loops where a picture is read in them: it took 7 seconds over one shader of
Liquid Glass, 25 over Polariscope's, with the window standing still, and ended the app over a third.

So write one way out, with what is left out in an if:

  float x = 0.0;
  if (wanted) {
    ...
    x = ...;
  }
  return x;

Run it from the repository's root. It lists each place and exits 1.
"""
import re
import subprocess
import sys

# Shaders that are quick there as they are, and how long Direct3D's compiler takes over them on a computer without a
# graphics card. Look again when one of them is changed.
QUICK = {
    'packages/liquid_glass_design_ui/shaders/blur.frag': '0.06 s',
    'packages/northern_lights_ui/shaders/northern_lights.frag': '0.34 s',
    'packages/streamline_ui/shaders/streamline.frag': '0.13 s',
}


def functions(text):
    """The name, where the body begins, and the body of each function."""
    at = 0
    while True:
        head = re.compile(r'(\w+)\s*\([^;{}()]*\)\s*\{').search(text, at)
        if not head:
            return
        end = closing(text, head.end() - 1)
        yield head[1], head.end(), text[head.end():end]
        at = end


def closing(text, at):
    """Where the bracket that opens at [at] closes."""
    pairs = {'{': '}', '(': ')'}
    depth = 0
    for i in range(at, len(text)):
        if text[i] == text[at]:
            depth += 1
        elif text[i] == pairs[text[at]]:
            depth -= 1
            if depth == 0:
                return i
    raise ValueError('a bracket never closes')


def blank(text):
    return re.sub(r'[^\n]', ' ', text)


def branch(text, which):
    """[text] as it is with the branch of this number of every #if, the last one where it has fewer."""
    lines = text.splitlines(keepends=True)
    groups, inside = [], []  # the branches of an #if, each from a line to a line
    for i, line in enumerate(lines):
        word = re.match(r'\s*#\s*(\w+)', line)
        if not word:
            continue
        if word[1] in ('if', 'ifdef', 'ifndef'):
            inside.append([i])
        elif word[1] in ('elif', 'else'):
            inside[-1].append(i)
            if word[1] == 'else':
                inside[-1].append(None)
        elif word[1] == 'endif':
            groups.append((inside.pop(), i))
        lines[i] = blank(line)
    for starts, end in groups:
        whole = starts[-1] is None
        starts = [s for s in starts if s is not None]
        taken = min(which, len(starts) - 1 if whole else len(starts))
        for k, start in enumerate(starts):
            if k != taken:
                for i in range(start, starts[k + 1] if k + 1 < len(starts) else end):
                    lines[i] = blank(lines[i])
    return ''.join(lines)


def faults(text):
    """The place of each fault in [text], and what it is."""
    text = re.sub(r'//[^\n]*|/\*.*?\*/', lambda m: blank(m[0]), text, flags=re.S)
    return sorted({f for which in range(1 + len(re.findall(r'#\s*el', text))) for f in found_in(branch(text, which))})


def found_in(text):
    found = list(functions(text))
    reads = {'texture'}
    while True:
        more = {name for name, _, body in found if re.search(r'\b(?:%s)\s*\(' % '|'.join(reads), body)}
        if more <= reads:
            break
        reads |= more
    for name, start, body in found:
        rest = re.sub(r'\breturn\b[^;]*;$', '', body.rstrip())
        for out in re.finditer(r'\breturn\b', rest):
            yield start + out.start(), f'{name} returns before its end'
        for loop in re.finditer(r'\b(?:for|while)\s*\(', body):
            after = closing(body, loop.end() - 1) + 1
            brace = re.compile(r'\s*\{').match(body, after)
            end = closing(body, brace.end() - 1) if brace else body.index(';', after)
            inside = body[after:end]
            early = re.search(r'\b(?:break|continue)\b', inside)
            if early and re.search(r'\b(?:%s)\s*\(' % '|'.join(reads), inside):
                yield start + after + early.start(), f'{name} leaves a loop that reads a picture'


def main():
    files = subprocess.run(
        ['git', 'ls-files', 'packages/*.frag', 'packages/*.glsl'], capture_output=True, text=True, check=True
    ).stdout.split()
    bad = 0
    for path in files:
        text = open(path, encoding='utf-8').read()
        found = list(faults(text))
        if path in QUICK:
            if not found:
                print(f'{path} has one way out of every function now: take it out of QUICK in tool/shaders.py.')
                bad += 1
            continue
        for at, what in found:
            line = text.count('\n', 0, at) + 1
            print(f'{path}:{line}: {what}')
            bad += 1
    if bad:
        sys.exit(f'{bad} to mend. tool/shaders.py says why and how.')
    print(f'{len(files)} files of shaders: one way out of every function.')


main()
