"""Tests of release.sh and stage.sh with stages made before, in a small repository of their own: python3 tool/release_test.py

dart, flutter, curl and gh are stand-ins that write down what they are asked; nothing reaches pub.dev or GitHub."""
import os
import pathlib
import re
import shutil
import subprocess
import tempfile
import unittest

TOOL = pathlib.Path(__file__).resolve().parent

FILES = {
    'pubspec.yaml': 'name: workspace\npublish_to: none\nworkspace:\n  - packages/ui_core\n  - packages/a_ui\n  - packages/b_ui\n',
    'packages/ui_core/pubspec.yaml': 'name: ui_core\nversion: 1.1.0\nresolution: workspace\n',
    'packages/ui_core/CHANGELOG.md': '## 1.1.0\n',
    'packages/ui_core/lib/ui_core.dart': 'const core = 1;\n',
    'packages/a_ui/pubspec.yaml': 'name: a_ui\nversion: 2.0.0\nresolution: workspace\ndependencies:\n  ui_core: ^1.1.0\n',
    'packages/a_ui/CHANGELOG.md': '## 2.0.0\n',
    'packages/a_ui/lib/a_ui.dart': 'const a = 1;\n',
    'packages/b_ui/pubspec.yaml': 'name: b_ui\nversion: 3.0.0\nresolution: workspace\ndependencies:\n  ui_core: ^1.1.0\n',
    'packages/b_ui/CHANGELOG.md': '## 3.0.0\n',
    'packages/b_ui/lib/b_ui.dart': 'const b = 1;\n',
    # Every package has passed.
    'tool/ci_pick.py': '',
}

# One program under four names. What is published stands in $FAKE/out, a line each, and every call in $FAKE/calls.
FAKE = r'''#!/usr/bin/env python3
import os, pathlib, re, subprocess, sys
me, args = pathlib.Path(sys.argv[0]).name, sys.argv[1:]
fake = pathlib.Path(os.environ['FAKE'])
out = fake / 'out'
def note(line):
    with open(fake / 'calls', 'a') as calls: calls.write(line + '\n')
def option(name): return next(a.split('=', 1)[1] for a in args if a.startswith(name + '='))
def spec(folder):
    text = (pathlib.Path(folder) / 'pubspec.yaml').read_text()
    return re.search('^name: (.*)', text, re.M)[1], (re.search('^version: (.*)', text, re.M) or [0, ''])[1], text
published = out.read_text().split('\n') if out.exists() else []
if me == 'flutter' and args[0] == '--version':
    print('{"frameworkVersion": "%s"}' % os.environ.get('FAKE_FLUTTER', '3.47.0'))
elif me == 'flutter':
    name, _, text = spec(option('--directory'))
    if name == 'pub_resolves_check':
        pins = re.findall(r'^  (\w+): "(\d[^"]*)"', text, re.M)
        note('resolve ' + ' '.join(' '.join(pin) for pin in pins))
        sys.exit(any(' '.join(pin) not in published for pin in pins))
elif me == 'dart' and args[0] == 'analyze':
    note('analyze ' + pathlib.Path(args[-1]).name)
elif me == 'dart' and '--dry-run' in args:
    print('Package has 0 warnings.')
elif me == 'dart' and '--force' in args:
    name, version, text = spec(option('--directory'))
    assert 'resolution: workspace' not in text
    note(f'publish {name} {version}')
    with open(out, 'a') as now: now.write(f'{name} {version}\n')
elif me == 'dart':
    subprocess.run(['tar', '-czf', option('--to-archive'), '-C', option('--directory'), '.'], check=True)
elif me == 'curl':
    package = args[-1].split('/')[-1]
    print(''.join('{"version":"%s"}' % line.split()[1] for line in published if line.startswith(package + ' ')))
elif me == 'gh':
    print('0')
'''


class StagesMadeBefore(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        # The repository and its stages, made once: each test has a copy.
        folder = tempfile.TemporaryDirectory()
        cls.addClassCleanup(folder.cleanup)
        cls.first = cls('make')
        cls.first.make(pathlib.Path(folder.name).resolve())

    def setUp(self):
        folder = tempfile.TemporaryDirectory()
        self.addCleanup(folder.cleanup)
        self.stand_in(pathlib.Path(folder.name).resolve())
        shutil.copytree(self.first.at, self.at, dirs_exist_ok=True)
        self.git('remote', 'set-url', 'origin', str(self.at / 'origin'))

    def stand_in(self, at):
        self.at, self.root, self.made, self.calls = at, at / 'repo', at / 'made', at / 'fake/calls'
        who = {f'GIT_{role}_{what}': value for role in ('AUTHOR', 'COMMITTER')
               for what, value in (('NAME', 'a'), ('EMAIL', '1+a@users.noreply.github.com'))}
        self.env = {**os.environ, **who, 'FAKE': str(at / 'fake'), 'PATH': f"{at / 'fake/bin'}:{os.environ['PATH']}", 'TMPDIR': str(at),
                    'PUB_CACHE': str(at / 'cache'), 'PUB_RESOLVES_EVERY': '1', 'PUB_RESOLVES_STEADY_EVERY': '0',
                    'GIT_CONFIG_GLOBAL': os.devnull, 'RELEASE_LOCK': ''}

    def make(self, at):
        self.stand_in(at)
        for name, text in FILES.items():
            self.write(name, text)
        for name in ('release.sh', 'stage.sh', 'pub_resolves.sh'):
            shutil.copy(TOOL / name, self.root / 'tool' / name)
        programs = at / 'fake/bin'
        programs.mkdir(parents=True)
        for name in ('dart', 'flutter', 'curl', 'gh'):
            (programs / name).write_text(FAKE)
            (programs / name).chmod(0o755)
        self.git('init', '-q', '-b', 'main')
        subprocess.run(['git', 'init', '-q', '--bare', str(self.at / 'origin')], check=True, env=self.env)
        self.git('remote', 'add', 'origin', str(self.at / 'origin'))
        self.commit()
        self.run_tool('stage.sh', '--coming', '--out', self.made, 'ui_core', 'a_ui', 'b_ui')
        self.calls.unlink()

    def write(self, name, text):
        path = self.root / name
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(text)

    def git(self, *args):
        return subprocess.run(['git', '-C', str(self.root), *args], check=True, env=self.env, capture_output=True, text=True).stdout

    def commit(self):
        self.git('add', '-A')
        self.git('commit', '-q', '-m', 'A change')
        self.git('push', '-q', 'origin', 'main')

    def run_tool(self, tool, *args, red=None, **env):
        """Runs [tool]; with [red] it has to fail and say that."""
        run = subprocess.run(['bash', str(self.root / 'tool' / tool), *map(str, args)], cwd=self.root, env={**self.env, **env},
                             capture_output=True, text=True, timeout=120)
        said = run.stdout + run.stderr
        self.assertEqual(run.returncode != 0, red is not None, said)
        self.assertIn(red or '', said)
        return said

    def called(self, *kinds):
        calls = self.calls.read_text().splitlines() if self.calls.exists() else []
        return [call for call in calls if call.split()[0] in kinds]

    def release(self, *args, **kwargs):
        return self.run_tool('release.sh', '--staged', self.made, *args, **kwargs)

    def refused(self, why, *args, **env):
        self.release(*args, red=why, **env)
        self.assertEqual(self.called('publish'), [], 'published though a stage was refused')

    def test_they_go_out_as_they_are(self):
        self.release()
        self.assertEqual(self.called('publish', 'analyze'), ['publish ui_core 1.1.0', 'publish a_ui 2.0.0', 'publish b_ui 3.0.0'])
        self.assertEqual(self.git('ls-remote', '--tags', 'origin').count('^{}'), 3)
        for name in ('ui_core', 'a_ui', 'b_ui'):
            same = subprocess.run(['diff', '-r', self.made / name, self.at / 'fds-release' / name], capture_output=True, text=True)
            self.assertEqual(same.stdout, '')

    def test_each_waits_until_pub_resolves_what_it_needs(self):
        self.release()
        self.assertEqual(self.called('resolve', 'publish'), [
            'publish ui_core 1.1.0', *3 * ['resolve ui_core 1.1.0'], 'publish a_ui 2.0.0', 'resolve ui_core 1.1.0', 'publish b_ui 3.0.0'])

    def test_it_waits_for_what_another_run_has_published_too(self):
        (self.at / 'fake/out').write_text('ui_core 1.1.0\n')
        self.release('a_ui')
        self.assertEqual(self.called('resolve', 'publish'), [*3 * ['resolve ui_core 1.1.0'], 'publish a_ui 2.0.0'])

    def test_a_changed_file_is_refused(self):
        (self.made / 'b_ui/lib/b_ui.dart').write_text('const b = 2;\n')
        self.refused('b_ui: the files of its stage')

    def test_a_file_more_is_refused(self):
        (self.made / 'b_ui/lib/more.dart').write_text('')
        self.refused('b_ui: the files of its stage')

    def test_a_stage_of_other_code_is_refused(self):
        self.write('packages/b_ui/lib/b_ui.dart', 'const b = 2;\n')
        self.commit()
        self.refused("b_ui: its stage in")
        self.refused("was made of other code than HEAD's", 'b_ui')

    def test_a_stage_checked_with_another_ui_core_is_refused(self):
        self.write('packages/ui_core/lib/ui_core.dart', 'const core = 2;\n')
        self.commit()
        self.refused("a_ui: its stage in", 'a_ui')

    def test_what_stands_outside_the_packages_may_change(self):
        self.write('README.md', 'Words.\n')
        self.commit()
        self.release()
        self.assertEqual(len(self.called('publish')), 3)

    def test_another_flutter_is_refused(self):
        self.refused('made with Flutter 3.47.0; this one is 3.50.3', FAKE_FLUTTER='3.50.3')

    def test_a_stage_of_the_day_before_yesterday_is_refused(self):
        note = self.made / 'b_ui.stage'
        made = int(re.search(r'^made (\d+)$', note.read_text(), re.M)[1])
        note.write_text(note.read_text().replace(f'made {made}', f'made {made - 86400 - 60}'))
        self.refused('b_ui: its stage in')

    def test_a_stage_without_its_note_is_refused(self):
        (self.made / 'b_ui.stage').unlink()
        self.refused('has no stage of it with a note of what it was made of')

    def test_uncommitted_changes_get_no_note(self):
        self.write('packages/ui_core/lib/ui_core.dart', 'const core = 2;\n')
        self.run_tool('stage.sh', '--coming', '--out', self.made, 'ui_core', 'a_ui')
        self.assertEqual([path.name for path in self.made.glob('*.stage')], ['b_ui.stage'])

    def test_a_rehearsal_looks_at_them_and_publishes_nothing(self):
        self.release('--no-push')
        self.assertEqual(self.called('publish', 'analyze'), [])
        (self.made / 'b_ui/lib/b_ui.dart').write_text('const b = 2;\n')
        self.refused('b_ui: the files of its stage', '--no-push')

    def test_without_them_each_is_staged_anew(self):
        self.run_tool('release.sh')
        self.assertEqual(self.called('publish', 'analyze'), [
            'analyze ui_core', 'publish ui_core 1.1.0', 'analyze a_ui', 'publish a_ui 2.0.0', 'analyze b_ui', 'publish b_ui 3.0.0'])
        self.assertEqual(self.called('resolve').count('resolve ui_core 1.1.0'), 8)

    def test_a_rehearsal_can_stage_some_at_a_time(self):
        self.run_tool('release.sh', '--no-push', '--jobs', '2')
        self.assertEqual(sorted(self.called('publish', 'analyze')), ['analyze a_ui', 'analyze b_ui', 'analyze ui_core'])


if __name__ == '__main__':
    unittest.main()
