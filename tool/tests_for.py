#!/usr/bin/env python3
"""Says which test files a change needs. It reads the code and runs nothing.

  python3 tool/tests_for.py --since <commit>       of what was changed since then
  python3 tool/tests_for.py packages/ui_core_test/lib/field_line.dart ...
  python3 tool/tests_for.py --checks               those that call a shared check, whatever was changed

It prints the folders of the workspace that have something to run, each with its test files or with "all". The answer for a
changed file:

  ui_core_test/lib      the tests that call what was changed there, in every package. All of ui_core_test and of tool/.
  a test, its helpers   the test itself; the tests that use what was changed in the helper.
  CHANGELOG.md          the package's tests that read it.
  screenshots/          none.
  skills/               those of tool/.
  any file              also the tests of every package that name it, or a folder it is in, by its path.
  anything else in      all of the package, of those that depend on it if it is in lib/, and of tool/, whose tests read the
  a package             packages' files. A map of which test runs which code will say less: see coverage().

What was changed are declarations, such as a function or a class, compared without their comments. Who uses one mentions its
name, in a declaration that somebody else may use in turn. Where this can't be read from the code, the answer is more tests,
never fewer.

tool/ci_pick.py asks tests_for() and callers(), and tool/test_package.dart runs only such files with --files.
"""
import functools
import os
import re
import subprocess
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

CHECKS = 'packages/ui_core_test'

# What the name of a shared check begins with: a function there that tests a component in every design system.
CHECK = re.compile(r'test[A-Z]')

# What the tests in tool/ read besides the packages, and what every package reads.
TOOLS_READ = re.compile(r'site/(examples/lib/components/|looks\.json$)')
WORKSPACE = ('pubspec.yaml', 'analysis_options.yaml')

# The tests that a run of a package takes, and what lies beside them.
ASIDE = re.compile(r'(example/)?test/')
CONFIG = 'flutter_test_config.dart'

# A comment, or a string, which may hold what looks like a comment.
_COMMENT_OR_STRING = re.compile(
    r"//[^\n]*|/\*.*?\*/|r?'''.*?'''|r?\"\"\".*?\"\"\"|r'[^'\n]*'|r\"[^\"\n]*\"|'(?:\\.|[^'\\\n])*'|\"(?:\\.|[^\"\\\n])*\"",
    flags=re.S)
# What a test reads by its path from the folder it runs in: its own files, its changelog, another package's files.
_PATH = re.compile(r"'((?:example/)?test(?:/[\w./-]*)?|CHANGELOG\.md|\.\.(?:/[\w./-]*)?)([$'])")
_DIRECTIVE = re.compile(r'^(import|export|part)\s+(?!of\b)([^;]*);', flags=re.M)
_TYPE = re.compile(r'(?:(?:abstract|base|final|sealed|interface|mixin|macro|augment)\s+)*'
                   r'(?:class|mixin|enum|typedef|extension\s+type(?:\s+const)?)\s+(\w+)')
_TYPE_ARGUMENTS = re.compile(r'<[\w\s,?.<>()]*>(?=\s*[({\[.])')
_MODIFIERS = {'final', 'const', 'late', 'var', 'external', 'static', 'covariant', 'required'}


def tests_for(folder, files, root=ROOT, before=None):
    """The test files in [folder], a folder of the workspace, that the changed [files] need, or None for all it has. A file that
    doesn't concern the folder is passed over. All paths are from [root], the repository as it is now. With [before], the
    commit since which the files were changed, only what differs in them counts."""
    return _choice(tuple(files), root, before).found.get(folder, set())


def callers(folder, root=ROOT):
    """The test files in [folder] that call a shared check, themselves or through a helper."""
    return _callers(root).found.get(folder) or set()


def coverage(folder, root=ROOT):
    """Which test files in [folder] run a file of a package's lib/, by the names of those files, from a map that a run with
    coverage makes; None while there is none. Whoever makes the first one has it read here. It has to know every test that is
    there now: one it doesn't know belongs to each answer."""
    return None


def has_map(folder, root=ROOT):
    """Whether tests_for() can say which tests in [folder] a change in the code of a package needs, or only "all"."""
    return coverage(folder, root) is not None


@functools.lru_cache(maxsize=None)
def _code(root):
    return _Code(root)


@functools.lru_cache(maxsize=None)
def _choice(files, root, before):
    return _Choice(_code(root), files, before)


@functools.lru_cache(maxsize=None)
def _callers(root):
    code = _code(root)
    return _Choice(code, (), None, [
        (code.library_of(file), name) for file in sorted(code.files) if file.startswith(CHECKS + '/lib/')
        for declaration in code.declarations(file) for name in declaration.names or () if CHECK.match(name)])


class _Code:
    """The Dart files of the workspace, and which of them sees which."""

    def __init__(self, root):
        self.root = root
        members = re.findall(r'^  - (\S+)$', self.read('pubspec.yaml'), flags=re.M)
        self.folders = [member for member in members if not member.endswith('/example')]
        self.tools = [folder for folder in self.folders if folder.startswith('tool/')]
        pubspecs = {member: self.read(member + '/pubspec.yaml') for member in members}
        packages = {re.search(r'^name: (\S+)', text, flags=re.M)[1]: member for member, text in pubspecs.items()}
        # Which folders depend on a package.
        self.dependents = {member: {self.folder(other) for other, text in pubspecs.items()
                                    if re.search(rf'^  {name}:', text, flags=re.M)} for name, member in packages.items()}
        self.files = {file for file in self.git('ls-files', '-co', '--exclude-standard', '--', *members).splitlines()
                      if file.endswith('.dart') and os.path.exists(os.path.join(root, file))}
        self._texts, self._declared = {}, {}
        imports, exports, self.library = {}, {}, {}
        for file in self.files:
            for kind, of in _DIRECTIVE.findall(self.text(file)):
                for uri in re.findall(r"'([^']+\.dart)'", of):
                    at = re.fullmatch(r'package:(\w+)/(.+)', uri)
                    if at and at[1] not in packages or uri.startswith('dart:'):
                        continue
                    target = f'{packages[at[1]]}/lib/{at[2]}' if at else os.path.normpath(os.path.join(os.path.dirname(file), uri))
                    if kind == 'part':
                        self.library[target] = file
                    else:
                        imports.setdefault(file, set()).add(target)
                        if kind == 'export':
                            exports.setdefault(file, set()).add(target)
        self.exports = exports
        # A library, which is a file and its parts, sees itself, and what it imports with all that this exports.
        self.parts, self.seen_by = {}, {}
        for file in self.files:
            self.parts.setdefault(self.library_of(file), []).append(file)
        for library in self.parts:
            for seen in {library}.union(*(self.exported(file) for file in imports.get(library, ()))):
                self.seen_by.setdefault(seen, set()).add(library)

    def read(self, file):
        with open(os.path.join(self.root, file), encoding='utf-8') as opened:
            return opened.read()

    def git(self, *arguments):
        return subprocess.run(['git', '-C', self.root, *arguments], check=True, capture_output=True, text=True).stdout

    def text(self, file):
        if file not in self._texts:
            self._texts[file] = self.read(file)
        return self._texts[file]

    def text_at(self, commit, file):
        """What [file] was at [commit], nothing if it wasn't there."""
        shown = subprocess.run(['git', '-C', self.root, 'show', f'{commit}:{file}'], capture_output=True, text=True)
        return shown.stdout if shown.returncode == 0 else ''

    def folder(self, file):
        """The folder of the workspace that [file] is in."""
        return max((folder for folder in self.folders if file == folder or file.startswith(folder + '/')), key=len, default=None)

    def library_of(self, file):
        while file in self.library:
            file = self.library[file]
        return file

    def exported(self, file):
        """[file] and what it exports."""
        found, left = set(), [file]
        while left:
            one = left.pop()
            if one not in found:
                found.add(one)
                left += self.exports.get(one, ())
        return found

    @functools.cached_property
    def paths(self):
        """The files and folders that the tests read by their paths, each with the file and the declaration that name it."""
        found = []
        for file in self.files:
            folder = self.folder(file)
            if not ASIDE.match(file[len(folder) + 1:]) or not _PATH.search(self.text(file)):
                continue
            # The tests of an example app run in its folder.
            for here in {folder, folder + '/example'} if file.startswith(folder + '/example/') else {folder}:
                for declaration in self.declarations(file):
                    for path, more in _PATH.findall(declaration.code):
                        # Up to a name that only the test knows.
                        named = path.rpartition('/')[0] if more == '$' else path
                        found.append((os.path.normpath(os.path.join(here, named)), file, declaration))
        return found

    def declarations(self, file):
        if file not in self._declared:
            self._declared[file] = _declarations(self.text(file))
        return self._declared[file]


class _Declaration:
    def __init__(self, code):
        self.code = code
        self.names = _names(code)
        self.words = set(re.findall(r'\w+', code))


def _declarations(text):
    """What [text], a file as dart format writes it, declares: each begins at the start of a line."""
    def calmed(match):
        # The lines of a string begin no declaration.
        return '' if match[0].startswith(('//', '/*')) else match[0].replace('\n', '\n ')

    blocks = []
    for line in _COMMENT_OR_STRING.sub(calmed, text).split('\n'):
        if not line.strip():
            continue
        # A type or an annotation on lines of its own goes with what follows.
        if blocks and (line[0] in ' })]>,;' or blocks[-1][-1].rstrip()[-1] not in ';}'):
            blocks[-1].append(line)
        else:
            blocks.append([line])
    codes = ['\n'.join(block) for block in blocks]
    return [_Declaration(code) for code in codes if not re.match(r'(import|export|part|library)\b', code)]


def _names(code):
    """The names by which others use the declaration [code], or None if that can't be told."""
    code = _COMMENT_OR_STRING.sub("''", code)
    while annotation := re.match(r'\s*@[\w.]+', code):
        code = code[annotation.end():]
        if code.startswith('('):
            code = code[_end(code, 0):]
    code = code.lstrip()
    named = _TYPE.match(code)
    if named:
        return {named[1]}
    if re.match(r'extension\b', code):
        # Its members are called without its name.
        body = code[code.index('{') + 1:code.rindex('}')]
        found = [declared.names for declared in _declarations(re.sub(r'^  ', '', body, flags=re.M))]
        name = re.match(r'extension\s+(?!on\b)(\w+)', code)
        return None if None in found else set().union({name[1]} if name else (), *found)
    found, last, at = set(), None, 0
    while at < len(code):
        word = re.compile(r'\w+').match(code, at)
        if word:
            last = None if word[0] in _MODIFIERS else word[0]
            at = word.end()
        elif code[at] == '<' or code[at] == '(' and last in (None, 'Function'):
            # The arguments of a type, a record or a function's type.
            at = _end(code, at)
        elif code[at] in '(={;,':
            if last in (None, 'operator'):
                return None
            found.add(last)
            if code[at] == '=' and code[at + 1:at + 2] != '>':
                at = _value_end(code, at + 1)
            if code[at:at + 1] != ',':
                return found
            at += 1
        else:
            at += 1
    return None


def _end(code, at):
    """Where the bracket that opens at [at] has closed."""
    depth = 0
    for place in range(at, len(code)):
        if code[place] in '<([{':
            depth += 1
        elif code[place] in ')]}' or code[place] == '>' and code[place - 1] != '=':
            depth -= 1
            if depth == 0:
                return place + 1
    return len(code)


def _value_end(code, at):
    """Where the value of a variable that begins at [at] ends: at the comma before the next variable, or the semicolon."""
    depth = 0
    while at < len(code) and (depth > 0 or code[at] not in ',;'):
        types = _TYPE_ARGUMENTS.match(code, at)
        depth += (code[at] in '([{') - (code[at] in ')]}')
        at = types.end() if types else at + 1
    return at


class _Choice:
    """The tests that changed files need, in every folder, and those that use what [asked] names."""

    def __init__(self, code, files, before, asked=()):
        self.code, self.before = code, before
        self.found = {}  # The tests by folder, None for all.
        self.used = set()  # The declarations that use what was changed.
        self.left = [*asked]  # What was changed and not looked for yet: the library, and a name or None for all of it.
        for file in files:
            folder = code.folder(file)
            place = file[len(folder) + 1:] if folder else file
            self.read_by(file)
            if folder is None:
                if file in WORKSPACE:
                    self.whole(*code.folders)
                elif TOOLS_READ.match(file):
                    self.whole(*code.tools)
            elif ASIDE.match(place) and file.endswith('.dart'):
                self.changed(file, self.hit)
            elif ASIDE.match(place):
                self.whole(folder)
            elif folder == CHECKS and re.match(r'lib/.*\.dart$', place):
                self.whole(folder, *code.tools)
                self.changed(file, self.use)
            elif place.startswith('skills/'):
                self.whole(*code.tools)
            elif place != 'CHANGELOG.md' and not place.startswith('screenshots/'):
                self.package(folder, place)
        self.follow()

    def whole(self, *folders):
        self.found.update(dict.fromkeys(folders))

    def package(self, folder, place):
        """Takes the tests that something in [folder] needs which isn't a test's."""
        self.whole(*self.code.tools)
        concerned = {folder}
        # dart fix alone reads the fixes. A change in an example or in the documentation stays in the package.
        if place == 'pubspec.yaml' or place.startswith('lib/') and 'fix_data' not in place:
            concerned |= self.code.dependents[folder]
        for one in concerned:
            known = coverage(one, self.code.root) if place.startswith('lib/') else None
            if known is None or f'{folder}/{place}' not in known:
                self.whole(one)
            else:
                for test in known[f'{folder}/{place}']:
                    self.test(test)

    def test(self, file):
        tests = self.found.setdefault(self.code.folder(file), set())
        if tests is not None:
            tests.add(file)

    def changed(self, file, take):
        """Has [take] take in each declaration that was changed in [file]."""
        code = self.code
        library = code.library_of(file)
        if file not in code.files:
            # Who still names it can't run.
            self.left.append((library, None))
            return
        if file.endswith('_test.dart'):
            self.test(file)
        old = code.text_at(self.before, file) if self.before else ''
        now, then = code.declarations(file), _declarations(old)
        directives = [{match[0] for match in _DIRECTIVE.finditer(text)} for text in (code.text(file), old)]
        if directives[0] == directives[1]:
            same = {one.code for one in now} & {one.code for one in then}
            different = [one for one in now + then if one.code not in same]
        else:
            # A name may mean something else now, here and in all that this file exports.
            different = now + then
            if any(not line.startswith('import') for line in directives[0] ^ directives[1]):
                self.left += [(one, None) for one in code.exported(library)]
        for one in different:
            take(file, one)

    def use(self, file, declaration):
        """Takes in that [declaration] in [file] was changed, or uses what was."""
        if declaration in self.used:
            return
        self.used.add(declaration)
        library = self.code.library_of(file)
        self.left += [(library, name) for name in declaration.names or {None}]

    def read_by(self, file):
        """Takes the tests that read [file], or the folder it is in, by its path."""
        for path, reader, declaration in self.code.paths:
            if (file + '/').startswith(path + '/'):
                self.hit(reader, declaration)

    def hit(self, file, declaration):
        """Takes the tests that need [declaration] in [file], which uses what was changed."""
        folder = self.code.folder(file)
        place = file[len(folder) + 1:]
        if file.endswith('/' + CONFIG):
            # It wraps every test beside and below it.
            for test in self.code.files:
                if test.startswith(file[:-len(CONFIG)]) and test.endswith('_test.dart'):
                    self.test(test)
        elif file.endswith('_test.dart'):
            self.test(file)
        elif not ASIDE.match(place) and folder != CHECKS:
            self.package(folder, place)
        self.use(file, declaration)

    def follow(self):
        done = set()
        while self.left:
            library, name = self.left.pop()
            if (library, name) in done or (library, None) in done:
                continue
            done.add((library, name))
            private = name is not None and name.startswith('_')
            for user in {library} if private else self.code.seen_by.get(library, ()):
                for file in self.code.parts[user]:
                    for declaration in self.code.declarations(file):
                        if declaration not in self.used and (name is None or name in declaration.words):
                            self.hit(file, declaration)


def main():
    files, before = sys.argv[1:], None
    checks = files == ['--checks']
    if checks:
        files = []
    elif files[:1] == ['--since'] and len(files) == 2:
        before = files[1]
        files = subprocess.run(['git', '-C', ROOT, 'diff', '--name-only', before, '--'], check=True, capture_output=True,
                               text=True).stdout.splitlines()
    elif not files or files[0].startswith('--'):
        sys.exit(__doc__)
    for folder in _code(ROOT).folders:
        tests = callers(folder) if checks else tests_for(folder, files, before=before)
        if tests is None:
            print(f'{folder}: all')
        elif tests:
            print('\n  '.join([f'{folder}:', *sorted(tests)]))


if __name__ == '__main__':
    main()
