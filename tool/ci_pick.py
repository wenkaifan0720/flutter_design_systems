#!/usr/bin/env python3
"""Picks the jobs of a run on GitHub: what the packages that go out wait for, and nothing of any other.

  a design system        its tests, with its analysis and API docs; its edition of Stint and its pages of the documentation
  ui_core, ui_core_test  the tests of both and of three design systems that stand for all, and the analysis of every package
  a tool in tool/        its tests

A run by hand takes names, with a comma between them:

  packages=gloss_ui      what it needs. "gloss", its name in site/looks.json, is its Stint and its pages alone.
  packages=untested      of ui_core what no run has passed with the code it has now. When all of that is green, the same of
                         each design system whose version is not out yet. So a job that was red runs again alone.
  packages=webkit        or another name in MORE: what else there is, for when its own subject has changed.

A pull request runs what the packages it changes need, and the Stint and pages it changes. A push runs nothing, nor does a
change of words, and nothing runs by the clock.

To see what a run by hand would pick, what a change of some files would, and which packages can't go out yet, as a job they
need has not passed with the code they have (tool/release.sh asks that):

  GITHUB_TOKEN="$(gh auth token)" python3 tool/ci_pick.py --only untested
  python3 tool/ci_pick.py packages/gloss_ui/lib/gloss_ui.dart
  GITHUB_TOKEN="$(gh auth token)" python3 tool/ci_pick.py --untested gloss_ui ui_core
"""
import functools
import json
import os
import re
import subprocess
import sys
import time
import urllib.error
import urllib.request

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

CORE = ['ui_core', 'ui_core_test']
STAND_INS = ['minimal_ui', 'civic_ui', 'frosted_ui']

# In how many jobs a package's tests run, where that is not one. Three are enough for Liquid Glass once half its tests are out.
PARTS = {'liquid_glass_design_ui': 5}

# The names of the other jobs: of a design system, and of ui_core.
PAGES = ': Stint and pages'
ANALYSIS = 'Every package on this ui_core'

# What runs beside that: with a package, if a file that it is about has changed since the package's last version, and by hand by
# its name. The first two are only asked for by hand.
MORE = {
    'site': None,  # The whole documentation, before it goes live.
    'newest': None,  # ui_core and the three design systems on Flutter's latest stable and beta.
    'webkit': ('liquid_glass_design_ui', r'packages/liquid_glass_design_ui/(.*\.frag|assets/programs_ahead\.js|'
                                         r'lib/src/(ahead\w*|programs)\.dart)|site/tool/programs_ahead_test\.mjs'),
    'raw_names': ('ui_core', r'tool/raw_canary/lib/.*'),
    'lowest': ('ui_core', r'packages/ui_core_test/pubspec\.yaml'),
}

# What a package's tests read of it. A change of words or pictures asks for no run.
WORDS = [f':(exclude,glob)packages/*/{words}' for words in ('*.md', 'skills/**', 'screenshots/**')]
# A change in a file with more than its version.
MORE_THAN_VERSION = '-G^([^v]|v[^e]|ve[^r])'

SKILL, SKILL_DIR = 'ui_core_design_system', 'tool/skill_evals/samples'


def read(path):
    with open(os.path.join(ROOT, path), encoding='utf-8') as file:
        return file.read()


def git(*arguments, check=True):
    return subprocess.run(['git', '-C', ROOT, *arguments], check=check, capture_output=True, text=True).stdout


class Repository:
    """The members of the workspace, by their names, and the packages of the design systems in the documentation."""

    def __init__(self):
        members = re.findall(r'^  - ((?:packages|tool)/[^/\s]+)$', read('pubspec.yaml'), flags=re.M)
        self.folders = {member.split('/')[1]: member for member in members} | {SKILL: SKILL_DIR}
        looks = json.loads(read('site/looks.json'))
        self.systems = {system: look['package'] for system, look in looks.items()}
        # Those that the documentation has in WebAssembly alone.
        self.wasm = {look['package'] for look in looks.values() if look.get('wasm')}

    def tests(self, name):
        parts = PARTS.get(name, 1)
        return [f'{name} ({part}/{parts})' for part in range(1, parts + 1)] if parts > 1 else [name]

    def needs(self, name):
        """The jobs that the package [name] needs before it goes out."""
        if name in CORE:
            return [ANALYSIS, *(job for one in CORE + STAND_INS for job in self.tests(one))]
        return self.tests(name) + [name + PAGES] * (name in self.systems.values())

    def missing(self, name):
        """Those of them that were red the last time they ran with the code that the package has now, or that never did."""
        code = set(CORE) if name in CORE else {name}
        had = [finished(run) for commit, run in runs() if not code & changed_since(commit)]
        return [job for job in self.needs(name) if not next((jobs[job] for jobs in had if job in jobs), False)]


def github(path):
    repository = os.environ.get('GITHUB_REPOSITORY') or re.search(
        r'github\.com[:/](.+?)(\.git)?$', git('remote', 'get-url', 'origin').strip())[1]
    request = urllib.request.Request(
        f'https://api.github.com/repos/{repository}/{path}',
        headers={'Accept': 'application/vnd.github+json', 'Authorization': f"Bearer {os.environ['GITHUB_TOKEN']}"})
    for attempt in range(4):
        try:
            with urllib.request.urlopen(request, timeout=30) as answer:
                return json.load(answer)
        except urllib.error.HTTPError as error:
            if error.code < 500 or attempt == 3:
                raise
            time.sleep(5 * 2 ** attempt)


def have(*commits):
    """Those of [commits] that are here. A checkout on GitHub has the last commit alone, and fetches them."""
    def fetched(*some):
        return subprocess.run(['git', '-C', ROOT, 'fetch', '-q', '--depth', '1', 'origin', *some], capture_output=True).returncode == 0

    # All in one go, and if GitHub no longer has one of them, each by itself.
    if commits and git('rev-parse', '--is-shallow-repository').strip() == 'true' and not fetched(*commits):
        for commit in commits:
            fetched(commit)
    return [commit for commit in commits if git('cat-file', '-t', commit, check=False)]


@functools.cache
def flutter(commit):
    return set(re.findall(r'flutter-version: (\d\S*)', git('show', f'{commit}:.github/workflows/ci.yaml')))


@functools.cache
def runs():
    """The last runs by hand with the Flutter of now, the newest first: each one's commit and its number."""
    listed = github('actions/workflows/ci.yaml/runs?event=workflow_dispatch&per_page=50')['workflow_runs']
    here = have(*{run['head_sha'] for run in listed})
    return [(run['head_sha'], run['id']) for run in listed
            if run['head_sha'] in here and flutter(run['head_sha']) == flutter('HEAD')]


@functools.cache
def finished(run):
    """The jobs of a run that have passed or failed, each with whether it passed. One that was stopped says nothing."""
    jobs, page = [], 1
    # GitHub answers 502 when it is asked for all of a large run at once.
    while len(jobs) == 25 * (page - 1):
        jobs += github(f'actions/runs/{run}/jobs?per_page=25&page={page}')['jobs']
        page += 1
    return {job['name']: job['conclusion'] == 'success' for job in jobs if job['conclusion'] in ('success', 'failure', 'timed_out')}


@functools.cache
def changed_since(commit):
    """The packages whose code has changed since."""
    return {file.split('/')[1] for file in git('diff', '--name-only', '--no-renames', commit, 'HEAD', '--', 'packages', *WORDS).splitlines()}


@functools.cache
def released():
    """The versions of every package that are out, by their tags: each one's commit."""
    versions = {}
    for commit, name, version in re.findall(r'^(\w+)\trefs/tags/(\w+)-v(\d[^\s^]*)', git('ls-remote', '--tags', 'origin'), flags=re.M):
        # The commit of a tag stands on the line after the tag's own.
        versions.setdefault(name, {})[version] = commit
    return versions


def last_release(name):
    """The commit of the last version of the package [name], where there is one."""
    versions = released().get(name, {})
    last = max(versions, key=lambda version: [int(number) for number in re.findall(r'\d+', version)[:3]], default=None)
    return next(iter(have(versions[last])), None) if last else None


def version(name):
    return re.search(r'^version: *(\S+)', read(f'packages/{name}/pubspec.yaml'), flags=re.M)[1]


class Pick:
    def __init__(self, repository):
        self.repository = repository
        self.packages = []  # Those that the run is for.
        self.jobs = []
        self.more = set()
        self.waiting = []  # The packages that packages=untested leaves until ui_core is green.

    def package(self, name, jobs=None):
        """Picks [jobs] of the package [name], or all that it needs."""
        self.packages.append('ui_core' if name in CORE else name)
        self.jobs += self.repository.needs(name) if jobs is None else jobs

    def beside(self, files):
        """Picks what of MORE the changed [files] are about, for the packages picked."""
        self.more.update(name for name, about in MORE.items() if about and about[0] in self.packages
                         and any(re.fullmatch(about[1], file) for file in files))

    def since_their_release(self):
        for name in {about[0] for about in MORE.values() if about} & set(self.packages):
            last = last_release(name)
            self.beside(git('diff', '--name-only', MORE_THAN_VERSION, last, 'HEAD').splitlines() if last else [])

    def named(self, names):
        for name in names:
            if name in self.repository.systems:
                self.jobs.append(self.repository.systems[name] + PAGES)
            elif name in self.repository.folders:
                self.package(name)
            elif name in MORE:
                self.more.add(name)
            else:
                sys.exit(f'No package, design system or check named {name}. See the head of tool/ci_pick.py.')

    def untested(self):
        going = [name for name, folder in self.repository.folders.items()
                 if folder.startswith('packages/') and version(name) not in released().get(name, {})]
        last = last_release('ui_core')
        core = set(CORE) & set(going) or not last or set(CORE) & changed_since(last)
        red = self.repository.missing('ui_core') if core else []
        if red:
            self.package('ui_core', red)
            self.waiting = [name for name in going if name not in CORE]
        else:
            for name in going:
                if name not in CORE and (red := self.repository.missing(name)):
                    self.package(name, red)

    def changed(self, files):
        """Picks for the changed [files] of a pull request."""
        names, pages = set(), set()
        for file in files:
            member = re.match(r'(?:packages|tool)/([^/]+)/(.*)', file)
            system = re.match(r'site/(?:study/(\w+)/|look_pages/(\w+)|examples/lib/(?:components/[^/]+/)?(\w+)/)', file)
            if file in ('pubspec.yaml', 'analysis_options.yaml'):
                names.add('ui_core')
            elif re.match(rf'skills/{SKILL}/|{SKILL_DIR}/', file):
                names.add(SKILL)
            elif member and file.startswith('packages/') and member[2].startswith('skills/'):
                names.add('package_skills')
            elif member and member[1] in self.repository.folders:
                if not re.match(r'[^/]+\.md$|screenshots/', member[2]):
                    names.add(member[1])
            elif member and file.startswith('packages/'):
                sys.exit(f'packages/{member[1]} is not in the workspace, so nothing here would test it. Add it to pubspec.yaml.')
            elif file.startswith('site/') and (system or not file.endswith('.md')):
                named = next(filter(None, system.groups()), None) if system else None
                named = self.repository.systems.get(named, named)
                # What all pages are made from is looked at in the three that stand for all.
                pages.update([named] if named in self.repository.systems.values() else STAND_INS)
        for name in sorted(names):
            self.package(name)
        self.jobs += [name + PAGES for name in sorted(pages)]

    def outputs(self):
        """What the workflow reads: the matrices of its jobs, and which of the others run."""
        jobs = list(dict.fromkeys(self.jobs))
        looks = {package + PAGES: system for system, package in self.repository.systems.items()}
        tests = []
        for job in jobs:
            if job in looks or job == ANALYSIS:
                continue
            name, part, parts = re.fullmatch(r'(\w+)(?: \((\d+)/(\d+)\))?', job).groups('1')
            folder = self.repository.folders[name]
            # The analysis of every package has the API docs of ui_core and ui_core_test. No other job builds the JavaScript of
            # a package that the documentation has in WebAssembly alone: the last part does, as the first has the analysis.
            tests.append({'name': job, 'package': name, 'dir': folder, 'part': int(part), 'parts': int(parts),
                          'api_docs': part == '1' and folder.startswith('packages/') and name in self.packages and name not in CORE,
                          'web': part == parts and name in self.repository.wasm})
        if 'site' in self.more:
            jobs += [job for name in STAND_INS if (job := name + PAGES) not in jobs]
        # The quick checks look at the folders of these alone, or at all.
        only = [folder for name in self.packages if (folder := self.repository.folders[name]).startswith('packages/')]
        return {'tests': tests, 'pages': [{'name': job, 'look': looks[job]} for job in jobs if job in looks],
                'analysis': ANALYSIS in jobs, 'more': sorted(self.more), 'only': '' if 'ui_core' in self.packages else ' '.join(only)}


def main():
    arguments, pick = sys.argv[1:], Pick(Repository())
    if arguments[:1] == ['--untested']:
        print('\n'.join(sorted(name for name in arguments[1:] if pick.repository.missing(name))))
        return
    if arguments[:1] == ['--only'] or os.environ.get('GITHUB_EVENT_NAME') == 'workflow_dispatch':
        names = re.findall(r'\w+', arguments[1] if arguments else os.environ['ONLY']) or ['untested']
        if 'untested' in names:
            pick.untested()
        pick.named(name for name in names if name != 'untested')
        pick.since_their_release()
    elif arguments:
        pick.changed(arguments)
        pick.beside(arguments)
    else:
        # The checkout is the pull request merged with its base, which is the first of the two commits before it.
        pick.changed(git('diff', '--name-only', '--no-renames', 'HEAD^1', 'HEAD').splitlines())
        pick.beside(git('diff', '--name-only', MORE_THAN_VERSION, 'HEAD^1', 'HEAD').splitlines())

    outputs = pick.outputs()
    lines = [f"{title}: {', '.join(said) or 'none'}" for title, said in (
        ('Tests', [job['name'] for job in outputs['tests']]),
        ('Every package analyzed', ['yes'] if outputs['analysis'] else []),
        ('Stint and pages', [job['name'].removesuffix(PAGES) for job in outputs['pages']]),
        ('More', outputs['more']))]
    if pick.waiting:
        lines.append(f"Not out yet, and run when ui_core is green, or by their names: {', '.join(pick.waiting)}")
    print('\n'.join(lines))
    if 'GITHUB_OUTPUT' in os.environ:
        with open(os.environ['GITHUB_OUTPUT'], 'a', encoding='utf-8') as output:
            output.writelines(f"{name}={value if isinstance(value, str) else json.dumps(value, separators=(',', ':'))}\n"
                              for name, value in outputs.items())
        with open(os.environ['GITHUB_STEP_SUMMARY'], 'a', encoding='utf-8') as summary:
            summary.writelines(f'- {line}\n' for line in lines)


if __name__ == '__main__':
    main()
