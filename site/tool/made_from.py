#!/usr/bin/env python3
"""Notes what the apps of a built site were made from, and says whether one of them would come out the same today.

build.sh --changed keeps the app that doesn't hold the changed design systems. It calls:

  made_from.py note <app> <site> <folder>   after docs/<app>/ is compiled into <site>: writes its sources into
                                            <site>/made-from.json. <folder> is Flutter's own of that build, whose lists
                                            name every file the compiler and the assets read.
  made_from.py check <app> <site>           ends with 3, and names what differs, unless each of these is as it was then
  made_from.py keep <app> <site> <new>      copies the app, the drawing engine it loads and its note into the site <new>

An app is made from
  - Flutter's version,
  - the packages that are compiled into it, and those whose fonts or pictures it has: their versions, their language
    versions, every file that was read, what their pubspec says under "flutter:", and the files beside their assets,
  - the site's own code among them: site/examples with the routes that generate.dart writes, stint_core, the editions,
  - site/examples/web, the plugins Flutter registers, the font for text without one, and the scripts that finish an app.
Files are compared by their content, so a package from packages/ is the same as the released one with the same files. The
fonts and pictures of a design system that isn't compiled in don't count: Flutter bundles them, but no page asks for any.
"""
import hashlib
import json
import re
import shutil
import sys
from pathlib import Path
from urllib.parse import unquote, urlparse

SITE = Path(__file__).resolve().parent.parent
EXAMPLES = 'design_system_examples'
TOOLS = ['build.sh', 'join_parts.dart', 'join_parts.js', 'prepare_fonts.dart']


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest() if path.is_file() else None


class Now:
    """The packages as pub resolved them, and Flutter."""

    def __init__(self):
        config = json.loads((SITE / '.dart_tool/package_config.json').read_text())
        self.flutter = Path(unquote(urlparse(config['flutterRoot']).path))
        self.roots, self.languages = {}, {}
        for package in config['packages']:
            uri = urlparse(package['rootUri'])
            root = Path(unquote(uri.path)) if uri.scheme else SITE / '.dart_tool' / unquote(uri.path)
            self.roots[package['name']] = root.resolve()
            self.languages[package['name']] = package['languageVersion']
        self.names = {root: name for name, root in self.roots.items()}

    def package_of(self, path):
        for folder in path.parents:
            if folder in self.names:
                return self.names[folder]
        sys.exit(f'made_from: {path} belongs to no package')

    def around(self):
        """What an app is made from besides its packages."""
        fonts = (SITE / 'tool/prepare_fonts.dart').read_text()
        package, font = re.search(r"font = 'packages/(\w+)/(.+)'", fonts).groups()
        flutter = json.loads((self.flutter / 'bin/cache/flutter.version.json').read_text())
        plugins = json.loads((SITE / 'examples/.flutter-plugins-dependencies').read_text())['plugins']['web']
        return {
            'Flutter': ' '.join(flutter[part] for part in ('frameworkVersion', 'frameworkRevision', 'engineRevision')),
            'the web plugins': sorted(plugin['name'] for plugin in plugins),
            'the list of design systems': sorted(look['package'] for look in looks()),
            'the default font': digest(self.roots[package] / font),
            **{f'site/tool/{tool}': digest(SITE / 'tool' / tool) for tool in TOOLS},
        }

    def package(self, name, files, folders):
        """What counts of a package: [files] by their content and [folders] by what lies in them."""
        root = self.roots[name]
        pubspec = (root / 'pubspec.yaml').read_text()
        version = re.search(r'^version: *(\S+)', pubspec, re.M)
        flutter = re.search(r'^flutter:.*\n(?:(?:[ #].*)?\n)*', pubspec, re.M)
        return {
            'version': version and version[1],
            'language': self.languages[name],
            'flutter': flutter and flutter[0].strip(),
            'folders': {
                folder: sorted(entry.name for entry in (root / folder).glob('[!.]*')) for folder in sorted(folders)
            },
            'files': {file: digest(root / file) for file in sorted(files)},
        }


def looks():
    return json.loads((SITE / 'looks.json').read_text()).values()


def read_by(folder):
    """The files that Flutter's lists in [folder] name, by list."""
    lists = {}
    for name in ('dart2js.d', 'dart2wasm.d', 'flutter_assets.d', 'web_resources.d'):
        if (folder / name).is_file():
            # The files it wrote, a colon, the files it read; a space in a name has a backslash before it.
            sources = (folder / name).read_text().split(': ', 1)[1]
            lists[name] = [Path(path.replace('\\ ', ' ')) for path in re.findall(r'(?:\\.|[^\s\\])+', sources)]
    if not {'flutter_assets.d', 'web_resources.d'} < lists.keys():
        sys.exit(f"made_from: {folder} doesn't list an app's sources. Flutter may write them another way now.")
    return lists


def note(app, site, folder):
    now, files, folders = Now(), {}, {}
    own = {look['package'] for look in looks()}
    own |= {f'stint_{package.removesuffix("_ui")}' for package in own}
    # The code first: it tells which design systems the app holds.
    for name, sources in sorted(read_by(folder).items(), key=lambda entry: not entry[0].startswith('dart2')):
        for path in sources:
            path = path.resolve()
            # Flutter's version stands for its files, and what pub and Flutter generate follows from the rest. Of a
            # pubspec.yaml package() takes what counts: a release of the other app's design system raises the examples' pin.
            if path.is_relative_to(now.flutter) or '.dart_tool' in path.parts or path.name in ('LICENSE', 'pubspec.yaml'):
                continue
            package = now.package_of(path)
            if not name.startswith('dart2') and package in own and package not in files:
                continue
            path = path.relative_to(now.roots[package])
            files.setdefault(package, set()).add(str(path))
            if not name.startswith('dart2') and path.parent != Path():
                folders.setdefault(package, set()).add(str(path.parent))
    noted = site / 'made-from.json'
    apps = json.loads(noted.read_text()) if noted.exists() else {}
    apps[app] = {
        'page': digest(site / 'docs' / app / 'index.html'),
        'around': now.around(),
        'packages': {name: now.package(name, files[name], folders.get(name, ())) for name in sorted(files)},
    }
    noted.write_text(json.dumps(apps, indent=1) + '\n')
    print(f"docs/{app}/ is made from {sum(map(len, files.values()))} files of {len(files)} packages")


def differing(app, site):
    """What docs/<app>/ of [site] was made from that is another now, a line each."""
    noted = site / 'made-from.json'
    then = json.loads(noted.read_text()).get(app) if noted.exists() else None
    if then is None:
        return [f"{noted} doesn't say what it was made from"]
    if then['page'] != digest(site / 'docs' / app / 'index.html'):
        return [f'{noted} tells of another build']
    now = Now()
    around, before = now.around(), then['around']
    lines = [what for what in sorted(around.keys() | before.keys()) if around.get(what) != before.get(what)]
    for name, was in then['packages'].items():
        if name not in now.roots:
            lines.append(f"{name}: the site doesn't use it any more")
            continue
        package = now.package(name, was['files'], was['folders'])
        what = []
        if package['version'] != was['version']:
            what.append(f"{was['version']} is {package['version']} now")
        if package['language'] != was['language'] or package['flutter'] != was['flutter']:
            what.append('pubspec.yaml')
        what += [f'the files in {at}/' for at in was['folders'] if package['folders'][at] != was['folders'][at]]
        files = [file for file in was['files'] if package['files'][file] != was['files'][file]]
        what += files[:3] + ([f'{len(files) - 3} more files'] if len(files) > 3 else [])
        if what:
            lines.append(f"{'site/examples' if name == EXAMPLES else name}: {', '.join(what)}")
    return lines


def check(app, site):
    lines = differing(app, site)
    if lines:
        print(f"build: docs/{app}/ of {site} can't stay. Since it was built, this has changed:", file=sys.stderr)
        print(*(f'  {line}' for line in lines), 'Build the whole site, without --changed.', sep='\n', file=sys.stderr)
        sys.exit(3)
    print(f'docs/{app}/ of {site} stays: nothing it was made from has changed')


def keep(app, site, new):
    shutil.copytree(site / 'docs' / app, new / 'docs' / app)
    [engine] = {
        match
        for file in (site / 'docs' / app).glob('*/flutter_bootstrap.js')
        for match in re.findall(r'canvaskit/[0-9a-f]{12}', file.read_text())
    }
    shutil.copytree(site / 'docs' / engine, new / 'docs' / engine, dirs_exist_ok=True)
    noted = new / 'made-from.json'
    apps = json.loads(noted.read_text())
    apps[app] = json.loads((site / 'made-from.json').read_text())[app]
    noted.write_text(json.dumps(apps, indent=1) + '\n')


if __name__ == '__main__':
    task = {'note 3': note, 'check 2': check, 'keep 3': keep}.get(f"{''.join(sys.argv[1:2])} {len(sys.argv) - 2}")
    if not task:
        sys.exit(__doc__)
    task(sys.argv[2], *map(Path, sys.argv[3:]))
