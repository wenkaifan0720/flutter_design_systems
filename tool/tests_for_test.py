"""Tests of tests_for.py, in a small repository of their own: python3 tool/tests_for_test.py"""
import os
import subprocess
import tempfile
import unittest

import tests_for

CHECKS = """
import 'src/pixels.dart';

/// Tests the line of a field.
void testFieldLine() {
  _measure();
}

Future<({int a, int b})> _measure() async => (a: ink(), b: 1);

@Deprecated('Use the line (below).')
void testFieldTop() => print('''
void testInAString() {}
''');
"""

SIZES = """
final _letters = <String, int>{'a': 1}; // with a word
int phone(bool wide) => wide ? 1 : 402;

const rows = 2 * (3 < 4 ? 1 : 2), columns = 3;
"""

FILES = {
    'pubspec.yaml': """
workspace:
  - packages/ui_core
  - packages/ui_core_test
  - packages/a_ui
  - packages/a_ui/example
  - packages/b_ui
  - tool/review
""",
    'packages/ui_core/pubspec.yaml': 'name: ui_core\n',
    'packages/ui_core/lib/ui_core.dart': 'class Raw {}\n',
    'packages/ui_core_test/pubspec.yaml': 'name: ui_core_test\n',
    'packages/ui_core_test/lib/field_line.dart': CHECKS,
    'packages/ui_core_test/lib/settle.dart': "extension Settles on Object {\n  void settleDown() {\n    print('');\n  }\n}\n",
    'packages/ui_core_test/lib/config.dart': 'void answerAll() {}\n',
    'packages/ui_core_test/lib/src/pixels.dart': 'int ink() => 1;\n\nint light() => 2;\n',
    'packages/ui_core_test/lib/sizes.dart': SIZES,
    'packages/ui_core/assets/letters.ttf': 'letters',
    'packages/ui_core_test/test/own_test.dart': 'void main() {}\n',
    'packages/a_ui/pubspec.yaml': 'name: a_ui\ndependencies:\n  ui_core: any\n',
    'packages/a_ui/lib/a_ui.dart': 'class A {}\n',
    'packages/a_ui/test/flutter_test_config.dart':
        "import 'package:ui_core_test/config.dart';\n\nvoid testExecutable() => answerAll();\n",
    'packages/a_ui/test/line_test.dart': "import 'package:ui_core_test/field_line.dart';\n\nvoid main() => testFieldLine();\n",
    'packages/a_ui/test/top_test.dart': "import 'package:ui_core_test/field_line.dart';\n\nvoid main() => testFieldTop();\n",
    'packages/a_ui/test/support.dart': """
import 'package:ui_core_test/field_line.dart';
export 'package:ui_core_test/settle.dart';

void lines() => testFieldLine();

const wide = 1440;
""",
    'packages/a_ui/test/helped_test.dart': "import 'support.dart';\n\nvoid main() => lines();\n",
    'packages/a_ui/test/wide_test.dart': "import 'support.dart';\n\nvoid main() => 1.settleDown(wide);\n",
    'packages/a_ui/test/phone_test.dart': "import 'package:ui_core_test/sizes.dart';\n\nvoid main() => phone(true);\n",
    'packages/a_ui/test/columns_test.dart': "import 'package:ui_core_test/sizes.dart';\n\nvoid main() => columns;\n",
    'packages/a_ui/test/letters_test.dart': "void main() => File('../ui_core/assets/letters.ttf');\n",
    'packages/a_ui/test/icons_test.dart': "void main() => File('../ui_core/icons/$name.svg');\n",
    'packages/a_ui/test/changelog_test.dart': "void main() => File('CHANGELOG.md');\n",
    'packages/a_ui/test/pages_test.dart': "void main() => Directory('test/pages');\n",
    'packages/a_ui/test/pages/one.dart': 'class One {}\n',
    'packages/a_ui/example/pubspec.yaml': 'name: a_ui_example\ndependencies:\n  a_ui: any\n',
    'packages/a_ui/example/lib/main.dart': 'void main() {}\n',
    'packages/a_ui/example/test/shown_test.dart': "import '../../test/support.dart';\n\nvoid main() => lines();\n",
    'packages/b_ui/pubspec.yaml': 'name: b_ui\ndependencies:\n  a_ui: any\n',
    'packages/b_ui/test/plain_test.dart': '// testFieldLine is not for this one.\nvoid main() {}\n',
    'tool/review/pubspec.yaml': 'name: review\n',
}

A = 'packages/a_ui/test/'
SHOWN = 'packages/a_ui/example/test/shown_test.dart'


class TestsFor(unittest.TestCase):
    def setUp(self):
        folder = tempfile.TemporaryDirectory()
        self.addCleanup(folder.cleanup)
        self.root = folder.name
        for file, text in FILES.items():
            self.write(file, text)
        self.git('init', '--quiet')
        self.git('add', '.')
        self.git('-c', 'user.name=t', '-c', 'user.email=t@example.com', 'commit', '--quiet', '-m', 'All')

    def git(self, *arguments):
        subprocess.run(['git', '-C', self.root, *arguments], check=True, capture_output=True)

    def write(self, file, text):
        path = os.path.join(self.root, file)
        os.makedirs(os.path.dirname(path), exist_ok=True)
        with open(path, 'w', encoding='utf-8') as opened:
            opened.write(text)

    def change(self, file, old, new):
        self.assertIn(old, FILES[file])
        self.write(file, FILES[file].replace(old, new))

    def asked(self, *files, folder='packages/a_ui', before='HEAD'):
        tests_for._code.cache_clear()
        tests_for._choice.cache_clear()
        found = tests_for.tests_for(folder, files, self.root, before)
        return found if found is None else {file.removeprefix(A) for file in found}

    def test_a_check_brings_those_that_call_it(self):
        line = 'packages/ui_core_test/lib/field_line.dart'
        self.change(line, 'b: 1', 'b: 2')
        self.assertEqual(self.asked(line), {'line_test.dart', 'helped_test.dart', SHOWN})
        self.assertEqual(self.asked(line, folder='packages/b_ui'), set())
        self.assertIsNone(self.asked(line, folder='packages/ui_core_test'))
        self.assertIsNone(self.asked(line, folder='tool/review'))
        # Without the commit it may be anything in the file.
        self.assertEqual(self.asked(line, before=None), {'line_test.dart', 'top_test.dart', 'helped_test.dart', SHOWN})

    def test_what_a_check_is_made_of(self):
        pixels = 'packages/ui_core_test/lib/src/pixels.dart'
        self.change(pixels, '=> 1', '=> 3')
        self.assertEqual(self.asked(pixels), {'line_test.dart', 'helped_test.dart', SHOWN})
        self.change(pixels, '=> 2', '=> 3')
        self.assertEqual(self.asked(pixels), set())

    def test_a_comment_changes_nothing(self):
        line = 'packages/ui_core_test/lib/field_line.dart'
        self.change(line, '/// Tests the line', '/// Says where the line')
        self.assertEqual(self.asked(line), set())

    def test_a_string_is_no_comment(self):
        line = 'packages/ui_core_test/lib/field_line.dart'
        self.change(line, 'void testInAString() {}', '// testInAString')
        self.assertEqual(self.asked(line), {'top_test.dart'})

    def test_who_calls_a_check(self):
        tests_for._code.cache_clear()
        tests_for._callers.cache_clear()
        # Not who uses a size alone, nor all that the package's configuration wraps.
        self.assertEqual(tests_for.callers('packages/a_ui', self.root),
                         {A + name for name in ('line_test.dart', 'top_test.dart', 'helped_test.dart')} | {SHOWN})
        self.assertEqual(tests_for.callers('packages/b_ui', self.root), set())

    def test_a_member_of_an_extension(self):
        settle = 'packages/ui_core_test/lib/settle.dart'
        self.change(settle, "''", "'down'")
        self.assertEqual(self.asked(settle), {'wide_test.dart'})

    def test_a_declaration_after_a_comment_on_the_line_before(self):
        sizes = 'packages/ui_core_test/lib/sizes.dart'
        self.change(sizes, '402', '390')
        self.assertEqual(self.asked(sizes), {'phone_test.dart'})

    def test_the_second_variable_of_a_declaration(self):
        sizes = 'packages/ui_core_test/lib/sizes.dart'
        self.change(sizes, 'columns = 3', 'columns = 4')
        self.assertEqual(self.asked(sizes), {'columns_test.dart'})

    def test_a_file_of_another_package_that_a_test_reads(self):
        self.assertEqual(self.asked('packages/ui_core/assets/letters.ttf'), {'letters_test.dart'})
        self.assertEqual(self.asked('packages/ui_core/assets/letters.ttf', folder='packages/b_ui'), set())
        # Which of the icons can't be read from the code.
        self.assertEqual(self.asked('packages/ui_core/icons/star.svg'), {'icons_test.dart'})

    def test_a_path_that_only_the_test_puts_together(self):
        self.write(A + 'up_test.dart', "const up = '..';\n\nvoid main() => File('$up/ui_core/thin.ttf');\n")
        self.git('add', '.')
        self.assertEqual(self.asked('packages/ui_core/thin.ttf'), {'up_test.dart'})

    def test_what_every_test_runs_in(self):
        everything = {file.removeprefix(A) for file in FILES if file.startswith(A) and file.endswith('_test.dart')}
        config = 'packages/ui_core_test/lib/config.dart'
        self.change(config, '{}', '{ print(1); }')
        self.assertEqual(self.asked(config), everything)
        config = A + 'flutter_test_config.dart'
        self.change(config, '=> answerAll()', '=> print(1)')
        self.assertEqual(self.asked(config), everything)

    def test_an_import_may_change_what_a_name_means(self):
        line = 'packages/ui_core_test/lib/field_line.dart'
        self.change(line, 'src/pixels.dart', 'src/drawn.dart')
        self.assertEqual(self.asked(line), {'line_test.dart', 'top_test.dart', 'helped_test.dart', SHOWN})

    def test_a_file_that_is_gone_brings_who_names_it(self):
        settle = 'packages/ui_core_test/lib/settle.dart'
        os.remove(os.path.join(self.root, settle))
        self.assertIn('wide_test.dart', self.asked(settle))
        os.remove(os.path.join(self.root, A + 'top_test.dart'))
        self.assertEqual(self.asked(A + 'top_test.dart'), set())

    def test_a_test_and_its_helper(self):
        self.assertEqual(self.asked(A + 'top_test.dart'), {'top_test.dart'})
        support = A + 'support.dart'
        self.change(support, '1440', '1200')
        self.assertEqual(self.asked(support), {'wide_test.dart'})
        self.assertEqual(self.asked(A + 'pages/one.dart'), {'pages_test.dart'})

    def test_the_rest_of_a_package(self):
        self.assertEqual(self.asked('packages/a_ui/CHANGELOG.md'), {'changelog_test.dart'})
        self.assertEqual(self.asked('packages/a_ui/screenshots/cover.png'), set())
        self.assertEqual(self.asked('packages/a_ui/skills/a/SKILL.md'), set())
        self.assertIsNone(self.asked('packages/a_ui/skills/a/SKILL.md', folder='tool/review'))
        for file in ('README.md', 'lib/a_ui.dart', 'dart_test.yaml', 'test/data.json', 'example/lib/main.dart'):
            self.assertIsNone(self.asked('packages/a_ui/' + file), file)
        # b_ui depends on a_ui, and a_ui on ui_core.
        self.assertIsNone(self.asked('packages/a_ui/lib/a_ui.dart', folder='packages/b_ui'))
        self.assertEqual(self.asked('packages/a_ui/README.md', folder='packages/b_ui'), set())
        self.assertIsNone(self.asked('packages/ui_core/lib/ui_core.dart'))
        self.assertEqual(self.asked('packages/ui_core/README.md'), set())

    def test_what_is_in_no_package(self):
        self.assertIsNone(self.asked('pubspec.yaml'))
        self.assertIsNone(self.asked('site/looks.json', folder='tool/review'))
        self.assertEqual(self.asked('site/looks.json', 'README.md', '.github/workflows/ci.yaml'), set())


if __name__ == '__main__':
    unittest.main()
