#!/usr/bin/env python3
"""Picks what CI tests, so that a change waits only for what it can break.

  By hand with packages=all     everything. A release waits for this run.
  By hand with packages=a,b     these packages, their pages of the documentation and their editions of Stint.
                                "packages" is every package without them, "site" the whole documentation and every
                                edition: the two halves of a run of everything, but for the tests named below.
                                "published" is only what pub.dev makes of every package, its API docs and its archive, and
                                Liquid Glass's shaders in WebKit on the latest Flutter. "newest" is the shared checks on
                                the newest Flutters, as every week.
  By hand with packages=untested  what has not passed yet with the code it has now, and what was red the last time. A
                                package runs again if its own folder has changed. If only ui_core or ui_core_test has, they,
                                the skill's samples and three design systems run, every package is analyzed, and in the
                                others only the tests that call a changed check do. Of the documentation and Stint a share
                                runs again that was red, and the pages and the edition of a design system that has changed;
                                all of them only for what they are all made from. The summary names what is left out, so
                                this is for a version on its way: a release still waits for packages=all.
  A pull request, a push        what it changes. If that is ui_core or ui_core_test, every package is analyzed too, and
                                three design systems run their tests; the release's run has them all.
  A push to main                of what it changes, what has not passed yet with the code it has now.
  Every week                    the whole documentation and every edition of Stint, and Liquid Glass's shaders in WebKit on
                                the latest Flutter; otherwise that runs before a release alone, with "published". And on
                                Flutter's latest stable the tests of every design system that call a check of ui_core_test,
                                and those of ui_core and ui_core_test; on its beta three design systems and these two. The
                                jobs are named for their Flutter and their packages, as in "Flutter 3.50.4: clay_ui,
                                gloss_ui". They tell what a new Flutter breaks: no release, no push and no run with
                                packages=untested looks at them.

Tests tagged `sweep` go through every combination, such as each part on six platforms. The others test each part and each
value once, so these run before a release: with packages=all, and in a package that is named by hand. Elsewhere the jobs of
a package that has such tests leave them out and say so, as in "comic_ui (1/2), short", and don't count for a release.

CI calls it without arguments: it reads the event from the environment, and writes the jobs' matrices to GITHUB_OUTPUT
and what they are to the run's summary. To see what it would pick for some changed files:

  python3 tool/ci_pick.py packages/gloss_ui/lib/gloss_ui.dart site/study/gloss_ui/lib/app.dart

To see what a run by hand would pick:

  GITHUB_TOKEN="$(gh auth token)" python3 tool/ci_pick.py --only untested

To see which packages have not passed on GitHub with the code they have at HEAD (tool/release.sh waits until none is left):

  GITHUB_TOKEN="$(gh auth token)" python3 tool/ci_pick.py --untested gloss_ui ui_core
"""
import functools
import json
import math
import os
import re
import subprocess
import sys
import time
import urllib.error
import urllib.request

import tests_for as by_change

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

# What tests_for() says of a folder all of whose tests run.
ALL = 'all'

# The skill's samples are a member of the workspace too, named for the skill.
SKILL, SKILL_DIR = 'ui_core_design_system', 'tool/skill_evals/samples'

# The design systems that stand for all of them when only ui_core changes.
STAND_INS = ['minimal_ui', 'civic_ui', 'frosted_ui']

# In how many parts a package's tests run, where one runner would take too long or has too little memory.
PARTS = {'liquid_glass_design_ui': 10, 'material_expressive_ui': 2, 'neumorphism_ui': 2, 'comic_ui': 2,
         'polariscope_ui': 2, 'retro_desktop_ui': 2, 'package_skills': 2, 'hologram_ui': 2, 'frosted_ui': 2}

# What the name of a job ends with when it leaves out the tests tagged `sweep`, and when it is a part of a package that runs
# without the others, as it was red.
SHORT, AGAIN = ', short', ', again'
LABEL = re.compile(rf'(\w+)(?: \((\d+)/(\d+)\))?({SHORT})?({AGAIN})?')

# What the name of a job begins with that runs some test files of the packages it names, and how many packages it takes.
SOME, TOGETHER = 'some tests of ', 5

# What the name of a job begins with that runs the shared checks on a newer Flutter, over how many jobs they are dealt on the
# latest of each channel, and where Flutter lists its releases.
AHEAD, AHEAD_JOBS = 'Flutter ', {'stable': 5, 'beta': 2}
RELEASES = 'https://storage.googleapis.com/flutter_infra_release/releases/releases_linux.json'

# The jobs that make the API docs and the archives (tool/api_docs.sh, tool/stage.sh) of all packages picked that are published,
# and the one that made both before.
PUBLISHED = ('API docs', 'Archives')
PUBLISHED_IN_ONE = 'As pub.dev will serve them'
PUBLISHING = ('tool/api_docs.sh', 'tool/stage.sh', 'tool/pub_resolves.sh')

# These start first, as GitHub starts a matrix in its order and a long job at the end is waited for. Each has a job of more
# than four minutes.
LONG = ['liquid_glass_design_ui', 'ui_core', 'comic_ui', 'terminal_ui', 'streamline_ui', 'neumorphism_ui', 'hologram_ui',
        'fluent2_design_ui', 'retro_desktop_ui', 'minimal_ui', 'civic_ui', 'clay_ui', 'package_skills', 'ledger_ui',
        'northern_lights_ui', 'frosted_ui', 'brutal_ui', 'polariscope_ui', 'sketch_ui']

# So many jobs of packages don't wait for the documentation's build where its checks do. The others stand behind those checks:
# of GitHub's 20 machines each goes to the job that has been ready longest, and the checks would be left for the end.
AT_ONCE = 12

# In how many parts the browser checks of the documentation's examples run.
EXAMPLES = 8

# Up to so many design systems, the documentation is built with their previews alone.
FEW = 8

# In how many parts Stint's tests run, those of every edition, and how many seconds the tests of a part take when it is of a
# few: a push or the release of one package waits for it.
STINT, STINT_SECONDS = 12, 300

# A change to one of these can break every package.
WORKSPACE = re.compile(r'(pubspec\.yaml|analysis_options\.yaml)$')

# What a package's tests read besides its own folder. None reads the pictures of a README.
# Nor what ui_core and ui_core_test have for themselves (CORE_ALONE).
SHARED = ['packages/ui_core', 'packages/ui_core_test', 'pubspec.yaml', 'analysis_options.yaml',
          *(f':(exclude,glob)packages/ui_core*/{own}' for own in ('test/**', 'example/**', 'doc/**', '*.md'))]
PICTURES = ':(exclude,glob)packages/*/screenshots/**'

# What the documentation and Stint are built from.
SITE = ['site', 'packages', 'pubspec.yaml', PICTURES, ':(exclude,glob)packages/*/test/**',
        ':(exclude,glob)packages/*/CHANGELOG.md', ':(exclude,glob)packages/*/lib/fix_data/**']
CORE = re.compile(r'(packages/ui_core(_test)?|tool/ui_core_review)/')

# For packages=untested: what of ui_core and ui_core_test no other package reads, what no tool and no API docs read of a
# package, and what is tried in WebKit.
CORE_ALONE = re.compile(r'packages/ui_core(_test)?/((test|example|doc)/|[^/]+\.md$)')
UNREAD = re.compile(r'packages/[^/]+/(screenshots/|CHANGELOG\.md$)|\.github/workflows/ci\.yaml$|tool/ci_pick\.py$')
TESTS = re.compile(r'packages/[^/]+/(example/)?test/')
CORE_LIB = 'packages/ui_core/lib/'
IN_WEBKIT = 'Shaders ahead in WebKit (3.47.0)'
ON_THIS_CORE = 'Every package on this ui_core'

# What the names of the jobs of the documentation and of Stint begin with, by their matrices.
DOCS = {'previews': 'Docs ', 'stint': 'Stint, '}
PAGES = 'pages of '
# The tests of the documentation's examples are a group of Stint's, and take two jobs.
THE_EXAMPLES = 'the examples'
OF_EXAMPLES = re.compile(r'site/examples/test/(?!stint_)\w+_test\.dart$|packages/ui_core_test/lib/')
# What deals out Stint's shares. How the shares of the documentation are dealt stands in its browser checks.
STINT_TIMES = 'site/tool/stint_times.txt'


def read(path):
    with open(os.path.join(ROOT, path), encoding='utf-8') as file:
        return file.read()


def git(*arguments):
    return subprocess.run(['git', '-C', ROOT, *arguments], check=True, capture_output=True, text=True).stdout


class Repository:
    """The members of the workspace, and the design systems of the documentation with their packages."""

    def __init__(self):
        members = re.findall(r'^  - (\S+)$', read('pubspec.yaml'), flags=re.M)
        if 'packages/*' in members:
            members += ['packages/' + name for name in sorted(os.listdir(os.path.join(ROOT, 'packages')))]
        self.folders = {member.split('/')[1]: member for member in sorted(members)
                        if re.fullmatch(r'(packages|tool)/[^/*]+', member)}
        if SKILL_DIR in members:
            self.folders[SKILL] = SKILL_DIR
        self.published = {name for name, folder in self.folders.items()
                          if not re.search(r'^publish_to: none', read(folder + '/pubspec.yaml'), flags=re.M)}
        self.systems = {system: entry['package'] for system, entry in json.loads(read('site/looks.json')).items()}
        # Those with tests tagged `sweep`.
        self.sweeping = {name for name, folder in self.folders.items()
                         if os.path.exists(os.path.join(ROOT, folder, 'dart_test.yaml'))
                         and re.search(r'^  sweep:', read(folder + '/dart_test.yaml'), flags=re.M)}


def stint_parts(editions):
    """In how many parts the Stint of these few [editions] is through in time: a part runs three suites at a time, but the
    tests of one edition one after the other (site/tool/stint_gate.sh)."""
    times = {}
    for line in read(STINT_TIMES).splitlines():
        if line and not line.startswith('#'):
            name, _, own, asked = line.split()
            times[name] = [sum(map(int, seconds.split('+'))) for seconds in (own, asked)]
    own = [times[edition][0] for edition in editions]
    everything = sum(own) + sum(times[edition][1] for edition in editions) + times['analysis'][0] + times['asked'][0]
    return max(math.ceil(everything / 3 / STINT_SECONDS), math.ceil(max(own) / STINT_SECONDS))


class Pick:
    def __init__(self, repository):
        self.repository = repository
        self.packages = set()
        self.whole = set()  # Those of them whose tests tagged `sweep` run too.
        self.published = set()  # Whose API docs and archive are checked besides those of the packages above.
        self.systems = set()  # Whose pages and edition of Stint are checked.
        self.site = False  # The whole documentation and every edition.
        self.analysis = False  # Every package is analyzed.
        self.newest = False  # Liquid Glass's shaders are tried on the latest Flutter as well.
        self.ahead = False  # The shared checks run on the newest Flutters.
        # With packages=untested:
        self.parts = {}  # The parts of some of the packages that run without the others.
        self.some = {}  # Of other packages the test files that run.
        self.left_out = set()  # The packages whose tests don't run with the ui_core of now.
        self.docs = self.webkit = None  # What else follows from the packages: whose API docs, and which versions of Flutter.
        self.of_site = {}  # The jobs of the documentation and of Stint.

    def everything(self):
        self.packages.update(self.repository.folders)
        self.site = True

    def named(self, names):
        for name in names:
            if name == 'site':
                self.site = True
            elif name == 'packages':
                self.packages.update(self.repository.folders)
            elif name == 'published':
                self.published.update(self.repository.published)
                self.newest = True
            elif name == 'newest':
                self.ahead = True
            elif name in self.repository.folders:
                self.packages.add(name)
                self.whole.add(name)
                self.systems.update(system for system, package in self.repository.systems.items() if package == name)
            else:
                sys.exit(f'No package named {name} in the workspace.')
        if self.packages & {'ui_core', 'ui_core_test'} and SKILL in self.repository.folders:
            self.packages.add(SKILL)

    def changed(self, files):
        folders, systems = self.repository.folders, self.repository.systems
        own = {package: system for system, package in systems.items()}
        for file in files:
            member = re.match(r'(packages|tool)/([^/]+)/', file)
            if WORKSPACE.fullmatch(file):
                self.packages.update(folders)
            elif file in ('.github/workflows/ci.yaml', 'tool/ci_pick.py'):
                self.everything()
            elif file in PUBLISHING:
                self.published.update(self.repository.published)
            elif file.startswith('site/'):
                study = re.match(r'site/study/([^/]+)/', file)
                page = re.match(r'site/look_pages/(\w+)\.md$', file)
                example = re.match(r'site/examples/lib/components/[^/]+/(\w+)/', file)
                system = own.get(study[1]) if study else page[1] if page else example[1] if example else None
                if system in systems:
                    self.systems.add(system)
                elif not file.endswith('.md'):
                    self.site = True
            elif member and member[2] in folders:
                self.packages.add(member[2])
            elif member and os.path.exists(os.path.join(ROOT, member[0], 'pubspec.yaml')):
                sys.exit(f'{member[0]} is not in the workspace, so nothing here would test it. Add it to pubspec.yaml.')
            if CORE.match(file):
                self.analysis = True
                self.packages.update({'ui_core', 'ui_core_test', *STAND_INS} & set(folders))
            if re.match(rf'(skills/{SKILL}|tool/skill_evals)/', file) or CORE.match(file):
                self.packages.update({SKILL} & set(folders))
            # The layout review reads every package. The skills name the packages' components and carry the examples.
            if file.startswith('packages/'):
                self.packages.update({'ui_core_review', 'package_skills'} & set(folders))
            if re.match(r'site/(examples/lib/components/|looks\.json$)', file):
                self.packages.update({'package_skills'} & set(folders))

    def jobs(self):
        """The matrices of the jobs that have one."""
        order = {name: place for place, name in enumerate(LONG)}
        packages = []
        for name in sorted(self.packages, key=lambda name: (order.get(name, len(order)), name)):
            parts = PARTS.get(name, 1)
            short = name in self.repository.sweeping - self.whole
            folder = self.repository.folders[name]
            for part in range(parts):
                if part + 1 not in self.parts.get(name, [part + 1]):
                    continue
                label = f'{name} ({part + 1}/{parts})' if parts > 1 else name
                packages.append({'package': name, 'dir': folder, 'folders': f'{folder} {folder}/example', 'shard': part,
                                 'shards': parts, 'label': label + SHORT * short + AGAIN * (name in self.parts),
                                 'files': '', 'tests': '--exclude-tags sweep' if short else ''})
        for names in together(self.some, self.repository.folders):
            folders = [self.repository.folders[name] for name in names]
            packages.append({'package': '', 'dir': '', 'shard': 0, 'shards': 1, 'label': SOME + ', '.join(names),
                             'folders': ' '.join(f'{folder} {folder}/example' for folder in folders),
                             'files': '--files ' + ','.join(file for name in names for file in sorted(self.some[name])),
                             'tests': '--exclude-tags sweep'})
        systems = self.repository.systems
        previews, stint, apps = [], [], ''
        if self.site:
            # The browser checks share the design systems themselves, by how long each takes.
            previews = [{'name': f'examples fit their frames and log no errors ({share}/{EXAMPLES})',
                         'examples': f'--share {share}/{EXAMPLES}'} for share in range(1, EXAMPLES + 1)]
            previews += [{'name': 'pages keep their rows and their lines', 'pages': '--share 1/2', 'neighbours': '--jobs 4'},
                         {'name': 'pages keep their rows, their focus and their settings', 'pages': '--share 2/2', 'rest': 'yes'}]
            stint = [{'name': f'every look ({part}/{STINT})', 'run': f'--part {part}/{STINT}'} for part in range(1, STINT + 1)]
        elif self.systems:
            chosen = [system for system in systems if system in self.systems]
            # The site is built with the previews and the Stint of these alone.
            apps = '--looks ' + ','.join(chosen) if len(chosen) <= FEW else ''
            for some in (chosen[at:at + 4] for at in range(0, len(chosen), 4)):
                # Blurs and glass take long without a graphics card. Their Stint is counted in the first part, so the pages have the second.
                parts = 3 if {'frosted', 'liquid_glass'} & set(some) else 1
                name, looks = 'pages of ' + ', '.join(some), '--looks ' + ','.join(some)
                dealt = {'pages': min(2, parts), 'presets': parts, 'neighbours': parts}
                previews += [{'name': f'{name} ({part}/{parts})' if parts > 1 else name,
                              'examples': f'{looks} --share {part}/{parts}',
                              **{check: looks for check, its in dealt.items() if its == part}}
                             for part in range(1, parts + 1)]
            editions = [systems[system] for system in chosen]
            parts = stint_parts(editions)
            stint = [{'name': ', '.join(editions) + (f' ({part}/{parts})' if parts > 1 else ''),
                      'run': f"--part {part}/{parts} {' '.join(editions)}"}
                     for part in range(1, parts + 1)]
        # On a Mac, of which GitHub has few and loses some: the latest Flutter, the empty one, only weekly and before a release.
        weekly = self.newest and self.site
        webkit = ['3.47.0'] * (weekly or 'liquid_glass_design_ui' in self.packages) + [''] * self.newest
        webkit = webkit if self.webkit is None else self.webkit
        published = sorted((self.packages | self.published if self.docs is None else self.docs) & self.repository.published)
        return {'packages': packages, 'published': ' '.join(published), 'previews': previews, 'apps': apps, 'stint': stint,
                'webkit': webkit, 'analysis': self.analysis and not self.packages >= set(self.repository.folders),
                'ahead': self.jobs_ahead() if self.ahead else [], **self.of_site}

    def jobs_ahead(self):
        """The jobs of the shared checks: on the latest stable those of every design system, on the beta those of the ones that
        stand for all. Each package in a job is a run of its own, on a line with its test files, or without any if all of them
        run."""
        folders = self.repository.folders
        callers = {name: sorted(by_change.callers(folder)) for name, folder in folders.items()}
        some = {name: files for name, files in callers.items() if files} | dict.fromkeys(['ui_core', 'ui_core_test'], ALL)
        on = {'stable': some, 'beta': {name: some[name] for name in ['ui_core', 'ui_core_test', *STAND_INS]}}
        return [{'name': f"{AHEAD}{version}: {', '.join(names)}", 'flutter': version, 'channel': channel,
                 'runs': '\n'.join(name if some[name] == ALL else f"{name} --files {','.join(some[name])}" for name in names)}
                for channel, version in newest_flutters().items()
                for names in together(on[channel], folders, AHEAD_JOBS[channel])]


def together(some, folders, jobs=None):
    """The packages that have [some] test files to run, a few to a job, as starting one takes longer than most of the files; or
    all of them dealt over so many [jobs]."""
    times = json.loads(read('tool/test_times.json'))

    @functools.cache
    def time(name):
        folder = folders[name]
        kept = times.get(folder, {})
        files = git('ls-files', f'{folder}/test/*_test.dart').splitlines() if some[name] == ALL else some[name]
        return 15 + sum(kept.get(file[len(folder) + 1:], kept.get('others', 1)) for file in files)

    most = len(some) if jobs else TOGETHER
    hands = [[] for _ in range(jobs or -(-len(some) // TOGETHER))]
    for name in sorted(some, key=time, reverse=True):
        min((hand for hand in hands if len(hand) < most), key=lambda hand: sum(map(time, hand))).append(name)
    return [sorted(hand) for hand in hands]


def newest_flutters():
    """The versions of Flutter's latest stable and of its beta, by their channels. After a new stable the beta may be the older
    one: then it is left out."""
    list_of_all = fetch(RELEASES)
    latest = {release['channel']: release['version'] for release in list_of_all['releases']
              if release['hash'] == list_of_all['current_release'].get(release['channel'])}

    def number(channel):
        return [int(part) for part in re.findall(r'\d+', latest[channel])[:3]]

    return {channel: latest[channel] for channel in ('stable', 'beta')
            if channel == 'stable' or number(channel) > number('stable')}


def github(path):
    repository = os.environ.get('GITHUB_REPOSITORY') or re.search(
        r'github\.com[:/](.+?)(\.git)?$', git('remote', 'get-url', 'origin').strip())[1]
    request = urllib.request.Request(
        f"{os.environ.get('GITHUB_API_URL', 'https://api.github.com')}/repos/{repository}/{path}",
        headers={'Accept': 'application/vnd.github+json', 'Authorization': f"Bearer {os.environ['GITHUB_TOKEN']}"})
    return fetch(request)


def fetch(request):
    for attempt in range(4):
        try:
            with urllib.request.urlopen(request, timeout=30) as answer:
                return json.load(answer)
        except urllib.error.HTTPError as error:
            if error.code < 500 or attempt == 3:
                raise
            time.sleep(5 * 2 ** attempt)


@functools.cache
def jobs_of(run):
    """The jobs of a run, 25 at a time: GitHub answers 502 when it is asked for all of a large run at once."""
    jobs = []
    while True:
        some = github(f'actions/runs/{run}/jobs?per_page=25&page={len(jobs) // 25 + 1}')['jobs']
        jobs += some
        if len(some) < 25:
            return jobs


def known(commit):
    return subprocess.run(['git', '-C', ROOT, 'cat-file', '-e', commit + '^{commit}'], capture_output=True).returncode == 0


def same_code(commit, paths):
    return subprocess.run(['git', '-C', ROOT, 'diff', '--quiet', commit, 'HEAD', '--', *paths], capture_output=True).returncode == 0


@functools.cache
def flutter(commit):
    return re.findall(r'flutter-version: (\S+)', git('show', f'{commit}:.github/workflows/ci.yaml'))


@functools.cache
def runs():
    """The latest runs with the Flutter of HEAD, the newest first: each one's commit and its number."""
    # A pull request is tested merged with its base, which is another commit than the run names.
    return [(run['head_sha'], run['id']) for run in github('actions/workflows/ci.yaml/runs?per_page=30')['workflow_runs']
            if run['event'] != 'pull_request' and known(run['head_sha'])
            and set(flutter(run['head_sha'])) == set(flutter('HEAD'))]


def runs_with(paths):
    """The latest runs that had the code of HEAD in [paths], and its Flutter: each one's commit, and its jobs with whether
    they passed."""
    for commit, run in runs():
        if same_code(commit, paths):
            yield commit, {job['name']: job['conclusion'] == 'success' for job in jobs_of(run)}


def finished(run):
    """The jobs of a run that have passed or failed, each with whether it passed. One that was stopped says nothing."""
    return {job['name']: job['conclusion'] == 'success' for job in jobs_of(run)
            if job['conclusion'] in ('success', 'failure', 'timed_out')}


def reads(folder):
    """What the tests in [folder] read besides SHARED: the tools read every package and the documentation's examples."""
    return [folder, PICTURES] if folder.startswith('packages/') else [
        folder, 'packages', 'site/examples/lib/components', 'site/looks.json', PICTURES]


def untested(repository, packages, short=False):
    """Those of [packages] whose tests, in all their parts, no run has passed with the code they have at HEAD, or whose API
    docs and archive none has. A run without the tests tagged `sweep` counts only if [short]."""
    tests = set(packages)
    published = {job: tests & repository.published for job in PUBLISHED}
    for commit, jobs in runs_with(SHARED):
        passed, picked = {}, set()
        for name, green in jobs.items():
            label = re.fullmatch(rf'(\w+)(?: \((\d+)/(\d+)\))?({SHORT})?', name)
            if label and label[1] in repository.folders:
                picked.add(label[1])
            if label and green and (short or not label[4]):
                passed.setdefault((label[1], int(label[3] or 1)), set()).add(int(label[2] or 1))
        whole = {package for (package, parts), done in passed.items() if len(done) == parts}

        def passed_in(job):
            """The packages that passed [job]: those the run picked, which is every one if it tested none."""
            green = jobs.get(job, jobs.get(PUBLISHED_IN_ONE))
            # In a run from before there were such jobs, each package's own made its API docs and its archive.
            return whole if green is None else picked or repository.published if green else set()

        done = {job: passed_in(job) for job in PUBLISHED}
        maybe = (tests & whole).union(*(published[job] & done[job] for job in PUBLISHED))
        same = {package for package in maybe if same_code(commit, reads(repository.folders[package]))}
        tests -= same & whole
        for job in PUBLISHED:
            published[job] -= same & done[job]
        if not tests.union(*published.values()):
            break
    return tests.union(*published.values())


def site_tested(repository):
    """Whether a run has passed the whole documentation and every edition of Stint with the code they have at HEAD."""
    whole = Pick(repository)
    whole.site = True
    names = {DOCS[matrix] + job['name'] for matrix in DOCS for job in whole.jobs()[matrix]}
    return any(names <= {name for name, green in jobs.items() if green} for _, jobs in runs_with(SITE))


@functools.cache
def changed_since(before):
    """The files changed since the commit [before], or None if that is unknown (a new branch, a base that is gone)."""
    return git('diff', '--name-only', '--no-renames', before, 'HEAD').splitlines() if before and known(before) else None


def tests_for(files, before):
    """The tests that the [files] changed since the commit [before] need: for each folder of the workspace that has some, its
    test files, or ALL."""
    found = {folder: by_change.tests_for(folder, files, before=before) for folder in Repository().folders.values()}
    return {folder: ALL if tests is None else sorted(tests) for folder, tests in found.items() if tests is None or tests}


class Untested:
    """What packages=untested picks: what no run has passed with the code it has at HEAD, and what the last run that had it
    found red."""

    def __init__(self, repository):
        self.repository = repository
        self.core = {'ui_core', 'ui_core_test', SKILL, *STAND_INS}

    def pick_into(self, pick):
        def reads_core(file):
            return file.startswith('packages/ui_core') and not CORE_ALONE.match(file)

        other_core = False
        for name, folder in self.repository.folders.items():
            passed = self.passed(name)
            parts = set(range(1, PARTS.get(name, 1) + 1))
            if parts - set(passed):
                pick.packages.add(name)
            if not passed:
                continue
            if parts - set(passed):
                pick.parts[name] = parts - set(passed)
            some = set().union(*(self.tests(name, commit) for commit in passed.values()))
            if some:
                pick.some[name] = some
            since = {file for commit in passed.values() for file in changed_since(commit)}
            other_core = other_core or any(map(reads_core, since))
            if any(self.of_core(commit).get(folder) == ALL for commit in passed.values()):
                pick.left_out.add(name)
        pick.analysis = other_core and self.asked(ON_THIS_CORE, reads_core)
        pick.docs = self.published()
        shaders = 'packages/liquid_glass_design_ui/'
        # The latest Flutter tells nothing of this code; "published" has it, before a release.
        pick.webkit = ['3.47.0'] * self.asked(
            IN_WEBKIT, lambda file: file.startswith(shaders) and not UNREAD.match(file) and not TESTS.match(file))
        whole = Pick(self.repository)
        whole.site = True
        pick.of_site = {matrix: self.site_jobs(matrix, whole.jobs()[matrix]) for matrix in DOCS}
        # With the previews of a few design systems alone, if every job is for the pages of some.
        some = Pick(self.repository)
        some.systems = {system for job in pick.of_site['previews'] if job['name'].startswith(PAGES)
                        for system in job['name'].removeprefix(PAGES).split(' (')[0].split(', ')}
        some = some.jobs()
        pick.of_site['apps'] = some['apps'] if some['previews'] == pick.of_site['previews'] else ''

    def site_jobs(self, matrix, jobs):
        """Those of [jobs], which are all of a [matrix] of the documentation or Stint, that no run has passed or the last one
        found red, and jobs for the design systems that have changed since."""
        names = {DOCS[matrix] + job['name']: job for job in jobs}
        left, asked = set(names), set()
        for commit, run in runs():
            if not left:
                break
            if matrix in self.on_site(commit)[0]:
                continue
            for job, green in finished(run).items():
                name = job.removesuffix(AGAIN)
                if name in left:
                    left.remove(name)
                    if not green:
                        asked.add(name)
                        if matrix == 'stint' and STINT_TIMES in changed_since(commit):
                            return jobs
        systems = {system for system in [*self.repository.systems, THE_EXAMPLES] if self.system_asked(matrix, system, set(names))}
        if len(systems) > len(self.repository.systems) / 2:
            return jobs
        of_systems = Pick(self.repository)
        of_systems.systems = systems - {THE_EXAMPLES}
        examples = [{'name': f'{THE_EXAMPLES} ({part}/2)', 'run': f'--part examples:{part}/2'} for part in (1, 2)]
        return [dict(job, name=job['name'] + AGAIN) for name, job in names.items() if name in left | asked] + \
            of_systems.jobs()[matrix] + examples * (matrix == 'stint' and THE_EXAMPLES in systems)

    def system_asked(self, matrix, system, whole):
        """Whether no run of a [matrix] had the design system [system] with the code it has, or the last one found it red. In
        a run that had the [whole], a red share runs again by itself."""
        name = self.repository.systems.get(system, system) if matrix == 'stint' else system
        for commit, run in runs():
            everything, systems = self.on_site(commit)
            if matrix in everything or system in systems:
                continue
            jobs = finished(run)
            if whole <= set(jobs):
                return False
            here, parts = [], 0
            for job, green in jobs.items():
                its = re.fullmatch(rf'{DOCS[matrix]}(?:{PAGES})?([\w, ]+?)(?: \(\d+/(\d+)\))?', job)
                if its and name in its[1].split(', '):
                    here.append(green)
                    parts = int(its[2] or 1)
            # A run that was stopped may have only some of the parts.
            if here and (len(here) == parts or not all(here)):
                return not all(here)
        return True

    @functools.cache
    def on_site(self, commit):
        """What has changed since [commit] of what the documentation and Stint are made from: the matrices of which it can
        break every job, and the design systems whose pages and editions it can break."""
        everything, systems = set(), set()
        for file in changed_since(commit):
            package = re.match(r'packages/([^/]+)/', file)
            if WORKSPACE.fullmatch(file):
                everything.update(DOCS)
            elif OF_EXAMPLES.match(file):
                systems.add(THE_EXAMPLES)
            elif package and not re.search(r'^packages/[^/]+/(skills/|lib/fix_data/|test_fixes/|[^/]+\.md$)', file) \
                    and not UNREAD.match(file) and not TESTS.match(file) and not CORE_ALONE.match(file):
                packages = STAND_INS if package[1] == 'ui_core' else [package[1]]
                systems.update(system for system, its in self.repository.systems.items() if its in packages)
            elif file.startswith('site/examples/test/') or file == 'site/tool/stint_gate.sh':
                everything.add('stint')
            elif re.match(r'site/tool/.*\.(mjs|js|css|html|py)$', file):
                everything.add('previews')
            elif file.startswith('site/') and file != STINT_TIMES:
                of_it = Pick(self.repository)
                of_it.changed([file])
                everything.update(DOCS if of_it.site else ())
                systems |= of_it.systems
        return everything, systems

    @functools.cache
    def tests(self, name, commit):
        """The test files of the package [name] that need what has changed since [commit]; None if they all do."""
        files, folder = changed_since(commit), self.repository.folders[name]
        read = [file for file in files if not UNREAD.match(file) and not CORE_ALONE.match(file)]
        if any(WORKSPACE.fullmatch(file) for file in files) or name in self.core and any(map(CORE.match, read)):
            return None
        if not folder.startswith('packages/'):
            of_it = Pick(self.repository)
            of_it.changed(read)
            return None if name in of_it.packages else set()
        some, by_map = self.of_packages(commit).get(folder, []), self.of_core(commit).get(folder, [])
        # What the files of ui_core concern is known of a package that has a map; of another it is left out.
        return None if some == ALL else set(some).union([] if by_map == ALL else by_map)

    @functools.cache
    def of_packages(self, commit):
        """What tool/tests_for.py says of the files of the packages changed since [commit], but for ui_core's library."""
        return tests_for([file for file in changed_since(commit)
                          if file.startswith('packages/') and not file.startswith(CORE_LIB)], commit)

    @functools.cache
    def of_core(self, commit):
        """What it says of those of ui_core's library."""
        return tests_for([file for file in changed_since(commit) if file.startswith(CORE_LIB)], commit)

    def passed(self, name):
        """The parts of the tests of [name] that passed the last time they ran, each with the commit from which on its tests
        have to run again only for what has changed."""
        parts = range(1, PARTS.get(name, 1) + 1)
        passed, red, since = {}, set(), None
        for commit, run in runs():
            if len(passed) + len(red) == len(parts):
                break
            if self.tests(name, commit) is None:
                continue
            here = {}
            for job, green in finished(run).items():
                label = LABEL.fullmatch(job)
                if label and label[1] == name:
                    here[int(label[2] or 1), int(label[3] or 1)] = green
                elif not green and re.fullmatch(rf'{name} \((latest stable|lowest versions)\)', job):
                    red.add(1)
                elif green and job.startswith(SOME) and name in job[len(SOME):].split(', '):
                    since = since or commit
            if not here:
                continue
            if not self.dealt_alike(name, commit) or {of for _, of in here} != {len(parts)}:
                # Its parts were others than now: all of them passed, or all are asked again.
                if all(here.values()) and len(here) < next(iter(here))[1]:
                    continue
                here = {(part, len(parts)): all(here.values()) for part in parts}
            for (part, _), green in here.items():
                if part not in passed and part not in red:
                    passed.update({part: since or commit} if green else {})
                    red.update(() if green else {part})
        return passed

    def dealt_alike(self, name, commit):
        """Whether the tests of [name] were dealt to its parts at [commit] as they are now."""
        folder = self.repository.folders[name]

        def times(at):
            kept = json.loads(git('show', f'{at}:tool/test_times.json'))
            return kept.get(folder), kept.get(folder + '/example')

        return PARTS.get(name, 1) == 1 or times(commit) == times('HEAD') and not any(
            file == 'tool/test_package.dart' or TESTS.match(file) and file.startswith(folder + '/')
            for file in changed_since(commit))

    def asked(self, job, reads):
        """Whether [job] was red the last time, or a file that it [reads] has changed since it passed."""
        for commit, run in runs():
            green = finished(run).get(job)
            if green is not None:
                return not green or any(map(reads, changed_since(commit)))
        return True

    def published(self):
        """The packages whose API docs or archive no run has passed with the code they have, or the last one found red."""
        asked = set()
        for job in PUBLISHED:
            left = set(self.repository.published)
            for commit, run in runs():
                same = left - self.published_otherwise(commit)
                jobs = finished(run) if same else {}
                green = jobs.get(job, jobs.get(PUBLISHED_IN_ONE))
                if green is None:
                    continue
                # Those the run picked, which is every one if it tested none.
                labels = [label for label in map(LABEL.fullmatch, jobs) if label and label[1] in self.repository.folders]
                had = same & {label[1] for label in labels if not label[5]} if labels else same
                asked |= set() if green else had
                left -= had
            asked |= left
        return asked

    def published_otherwise(self, commit):
        """The packages whose API docs or archive may be others than at [commit]."""
        files = [file for file in changed_since(commit) if not UNREAD.match(file) and not TESTS.match(file)]
        if any(file in PUBLISHING or WORKSPACE.fullmatch(file) for file in files):
            return self.repository.published
        return {file.split('/')[1] for file in files if file.startswith('packages/')}


def pushed(pick, before):
    """Picks what the files changed since the commit [before] concern and no run has passed with the code it has at HEAD."""
    files = changed_since(before)
    pick.everything() if files is None else pick.changed(files)
    left = untested(pick.repository, pick.packages | pick.published, short=True)
    pick.packages &= left
    pick.published &= left
    pick.analysis = pick.analysis and 'ui_core' in pick.packages
    if (pick.site or pick.systems) and site_tested(pick.repository):
        pick.site, pick.systems = False, set()


def in_turn(jobs):
    """The [jobs] with those of packages that stand behind the documentation's checks in a matrix of their own (AT_ONCE)."""
    packages = jobs['packages']
    at_once = AT_ONCE if jobs['previews'] else len(packages)
    return {**jobs, 'packages': packages[:at_once], 'packages_later': packages[at_once:]}


def main():
    pick = Pick(Repository())
    event, only = os.environ.get('GITHUB_EVENT_NAME'), os.environ.get('ONLY', 'all')
    if sys.argv[1:2] == ['--only']:
        event, only, sys.argv[1:] = 'workflow_dispatch', sys.argv[2], []
    if sys.argv[1:2] == ['--untested']:
        print('\n'.join(sorted(untested(pick.repository, sys.argv[2:]))))
        return
    if len(sys.argv) > 1:
        pick.changed(sys.argv[1:])
    elif event == 'workflow_dispatch':
        names = only.replace(' ', '')
        if names in ('', 'all'):
            pick.everything()
            pick.whole.update(pick.packages)
        elif names == 'untested':
            Untested(pick.repository).pick_into(pick)
        else:
            pick.named(filter(None, names.split(',')))
    elif event == 'schedule':
        pick.site = pick.newest = pick.ahead = True
    elif event == 'pull_request':
        pick.changed(git('diff', '--name-only', f"origin/{os.environ['BASE']}...HEAD").splitlines())
    else:
        pushed(pick, os.environ.get('BEFORE'))

    jobs = pick.jobs()
    lines = [f"Packages: {', '.join(job['label'] for job in jobs['packages']) or 'none'}",
             f"API docs and archives: {jobs['published'] or 'none'}",
             f"Documentation: {'; '.join(job['name'] for job in jobs['previews']) or 'none'}",
             f"Stint: {'; '.join(job['name'] for job in jobs['stint']) or 'none'}",
             f"Shaders ahead in WebKit: {', '.join(version or 'latest stable' for version in jobs['webkit']) or 'none'}",
             f"Shared checks on the newest Flutters: {'; '.join(job['name'] for job in jobs['ahead']) or 'none'}",
             f"Every package analyzed: {'yes' if jobs['analysis'] else 'no'}"]
    if only == 'untested':
        lines += [f"Test files for what they call or read: "
                  f"{', '.join(f'{name} {len(some)}' for name, some in sorted(pick.some.items())) or 'none'}",
                  f"Not tested with the ui_core of now: {', '.join(sorted(pick.left_out - pick.packages)) or 'none'}",
                  'Not enough for a release, which waits for packages=all']
    print('\n'.join(lines))
    if 'GITHUB_OUTPUT' in os.environ:
        with open(os.environ['GITHUB_OUTPUT'], 'a', encoding='utf-8') as output:
            for name, value in in_turn(jobs).items():
                output.write(f"{name}={value if isinstance(value, str) else json.dumps(value, separators=(',', ':'))}\n")
        with open(os.environ['GITHUB_STEP_SUMMARY'], 'a', encoding='utf-8') as summary:
            summary.write('\n'.join('- ' + line for line in lines) + '\n')


if __name__ == '__main__':
    main()
