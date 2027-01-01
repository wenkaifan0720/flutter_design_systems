#!/usr/bin/env python3
"""Checks that made_from.py sees every kind of change to what an app was made from, and no change that isn't one.

  python3 site/tool/made_from_test.py
"""
import contextlib
import io
import json
import tempfile
import unittest
from pathlib import Path

import made_from

PUBSPEC = """name: {}
version: 1.0.0
dependencies:
  flutter:
    sdk: flutter
flutter:
  fonts:
    - asset: a.ttf
"""


class MadeFrom(unittest.TestCase):
    """A site whose app holds gloss_ui, with liquid_glass_design_ui beside it for its fonts alone."""

    def setUp(self):
        folder = tempfile.TemporaryDirectory()
        self.addCleanup(folder.cleanup)
        self.root = Path(folder.name).resolve()
        made_from.SITE = self.root / 'site'
        packages = {
            'ui_core': '../packages/ui_core',
            'gloss_ui': '../packages/gloss_ui',
            'liquid_glass_design_ui': '../packages/liquid_glass_design_ui',
            'stint_core': 'study/stint_core',
            'design_system_examples': 'examples',
            'flutter': '../flutter/packages/flutter',
        }
        for name, at in packages.items():
            self.put(f'site/{at}/pubspec.yaml', PUBSPEC.format(name))
            self.put(f'site/{at}/lib/a b.dart', f'// {name}')
            self.put(f'site/{at}/fonts/a.ttf', name)
        self.put('flutter/bin/cache/flutter.version.json', json.dumps(
            {'frameworkVersion': '3.47.0', 'frameworkRevision': 'a', 'engineRevision': 'b'}))
        self.put('site/looks.json', json.dumps(
            {look: {'package': f'{look}_ui'} for look in ('gloss', 'liquid_glass_design')}))
        self.put('site/examples/.flutter-plugins-dependencies', '{"plugins": {"web": [{"name": "launcher"}]}}')
        self.put('site/examples/web/index.html', 'page')
        for tool in made_from.TOOLS:
            self.put(f'site/tool/{tool}', tool)
        self.put('site/tool/prepare_fonts.dart', "const font = 'packages/liquid_glass_design_ui/fonts/default.ttf';")
        self.put('packages/liquid_glass_design_ui/fonts/default.ttf', 'default')
        self.config = {
            'flutterRoot': f'file://{self.root}/flutter',
            'packages': [
                {'name': name, 'rootUri': f'../{at}', 'languageVersion': '3.13'} for name, at in packages.items()
            ],
        }
        self.put('site/.dart_tool/package_config.json', json.dumps(self.config))

        def listed(*paths):
            return 'out: ' + ' '.join(str((self.root / 'site' / path).resolve()).replace(' ', '\\ ') for path in paths)

        code = [f'{at}/lib/a b.dart' for name, at in packages.items() if name != 'liquid_glass_design_ui']
        self.put('built/dart2js.d', listed(*code))
        assets = [f'{at}/fonts/a.ttf' for at in packages.values()]
        self.put('built/flutter_assets.d', listed('examples/pubspec.yaml', *assets))
        self.put('built/web_resources.d', listed('examples/web/index.html'))
        self.put('last/docs/examples/index.html', 'the app')
        self.put('last/docs/examples/0123456789ab/flutter_bootstrap.js', "'../../canvaskit/ba9876543210/'")
        self.put('last/docs/canvaskit/ba9876543210/canvaskit.js', 'engine')
        with contextlib.redirect_stdout(io.StringIO()):
            made_from.note('examples', self.root / 'last', self.root / 'built')

    def put(self, path, text):
        path = self.root / path
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(text)

    def differing(self):
        return made_from.differing('examples', self.root / 'last')

    def test_nothing_changed(self):
        self.assertEqual(self.differing(), [])

    def test_the_other_design_system_changed(self):
        at = 'packages/liquid_glass_design_ui'
        self.put(f'{at}/lib/a b.dart', 'new')
        self.put(f'{at}/fonts/a.ttf', 'new')
        self.put(f'{at}/pubspec.yaml', PUBSPEC.format('liquid_glass_design_ui').replace('1.0.0', '1.1.0'))
        # A release raises the version that the examples ask for.
        pubspec = PUBSPEC.format(made_from.EXAMPLES).replace('dependencies:', 'dependencies:\n  liquid_glass_design_ui: ^1.1.0')
        self.put('site/examples/pubspec.yaml', pubspec)
        self.assertEqual(self.differing(), [])

    def test_released_package_with_the_same_files(self):
        (self.root / 'packages/ui_core').rename(self.root / 'cache')
        self.config['packages'][0]['rootUri'] = f'file://{self.root}/cache'
        self.put('site/.dart_tool/package_config.json', json.dumps(self.config))
        self.assertEqual(self.differing(), [])

    def test_changes(self):
        version = PUBSPEC.replace('1.0.0', '1.1.0')
        for path, text, line in [
            ('packages/ui_core/lib/a b.dart', 'new', 'ui_core: lib/a b.dart'),
            ('packages/ui_core/pubspec.yaml', version.format('ui_core'), 'ui_core: 1.0.0 is 1.1.0 now'),
            ('packages/gloss_ui/fonts/a.ttf', 'new', 'gloss_ui: fonts/a.ttf'),
            ('packages/gloss_ui/fonts/b.ttf', 'new', 'gloss_ui: the files in fonts/'),
            ('packages/gloss_ui/pubspec.yaml', PUBSPEC.format('gloss_ui') + '  more: true\n', 'gloss_ui: pubspec.yaml'),
            ('site/study/stint_core/lib/a b.dart', 'new', 'stint_core: lib/a b.dart'),
            ('site/examples/lib/a b.dart', 'new', 'site/examples: lib/a b.dart'),
            ('site/examples/web/more.js', 'new', 'site/examples: the files in web/'),
            ('site/tool/build.sh', 'new', 'site/tool/build.sh'),
            ('packages/liquid_glass_design_ui/fonts/default.ttf', 'new', 'the default font'),
            ('site/examples/.flutter-plugins-dependencies', '{"plugins": {"web": []}}', 'the web plugins'),
            ('last/docs/examples/index.html', 'another', f"{self.root}/last/made-from.json tells of another build"),
        ]:
            with self.subTest(line):
                file = self.root / path
                before = file.read_text() if file.exists() else None
                self.put(path, text)
                self.assertEqual(self.differing(), [line])
                file.unlink()
                if before is not None:
                    self.put(path, before)
        self.assertEqual(self.differing(), [])

    def test_resolution(self):
        for change, line in [
            (lambda config: config['packages'].pop(0), "ui_core: the site doesn't use it any more"),
            (lambda config: config['packages'][0].update(languageVersion='3.14'), 'ui_core: pubspec.yaml'),
        ]:
            config = json.loads(json.dumps(self.config))
            change(config)
            self.put('site/.dart_tool/package_config.json', json.dumps(config))
            self.assertEqual(self.differing(), [line])

    def test_no_note(self):
        (self.root / 'last/made-from.json').unlink()
        self.assertIn("doesn't say what it was made from", self.differing()[0])

    def test_keep(self):
        self.put('new/made-from.json', '{"examples-wasm": 1}')
        made_from.keep('examples', self.root / 'last', self.root / 'new')
        self.assertTrue((self.root / 'new/docs/canvaskit/ba9876543210/canvaskit.js').exists())
        self.assertEqual(made_from.differing('examples', self.root / 'new'), [])
        self.assertIn('examples-wasm', json.loads((self.root / 'new/made-from.json').read_text()))


if __name__ == '__main__':
    unittest.main()
