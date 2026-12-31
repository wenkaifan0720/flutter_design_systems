#!/usr/bin/env python3
"""Picks what CI tests, so that a change waits only for what it can break.

  By hand with packages=all     everything. A release waits for this run.
  By hand with packages=a,b     these packages, their pages of the documentation and their editions of Stint.
                                "packages" is every package without them, "site" the whole documentation and every
                                edition: the two halves of a run of everything, but for the tests named below.
                                "published" is only what pub.dev makes of every package, its API docs and its archive.
  A pull request, a push        what it changes. If that is ui_core or ui_core_test, every package is analyzed too, and
                                three design systems run their tests; the release's run has them all.
  A push to main                of what it changes, what has not passed yet with the code it has now.
  Every week                    the whole documentation and every edition of Stint, and Liquid Glass's shaders in WebKit on
                                the latest Flutter; otherwise that runs before a release and when its files change.

Tests tagged `sweep` go through every combination, such as each part on six platforms. The others test each part and each
value once, so these run before a release: with packages=all, and in a package that is named by hand. Elsewhere the jobs of
a package that has such tests leave them out and say so, as in "comic_ui (1/2), short", and don't count for a release.

CI calls it without arguments: it reads the event from the environment, and writes the jobs' matrices to GITHUB_OUTPUT
and what they are to the run's summary. To see what it would pick for some changed files:

  python3 tool/ci_pick.py packages/gloss_ui/lib/gloss_ui.dart site/study/gloss_ui/lib/app.dart

To see which packages have not passed on GitHub with the code they have at HEAD (tool/release.sh waits until none is left):

  GITHUB_TOKEN="$(gh auth token)" python3 tool/ci_pick.py --untested gloss_ui ui_core
"""
import json
import os
import re
import subprocess
import sys
import time
import urllib.error
import urllib.request

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

# The skill's samples are a member of the workspace too, named for the skill.
SKILL, SKILL_DIR = 'ui_core_design_system', 'tool/skill_evals/samples'

# The design systems that stand for all of them when only ui_core changes.
STAND_INS = ['minimal_ui', 'civic_ui', 'frosted_ui']

# In how many parts a package's tests run, where one runner would take too long or has too little memory.
PARTS = {'liquid_glass_design_ui': 10, 'material_expressive_ui': 2, 'neumorphism_ui': 2, 'comic_ui': 2,
         'polariscope_ui': 2, 'retro_desktop_ui': 2, 'package_skills': 2, 'hologram_ui': 2, 'frosted_ui': 2}

# What the name of a job ends with when it leaves out the tests tagged `sweep`.
SHORT = ', short'

# The jobs that make the API docs and the archives (tool/api_docs.sh, tool/stage.sh) of all packages picked that are published,
# and the one that made both before.
PUBLISHED = ('API docs', 'Archives')
PUBLISHED_IN_ONE = 'As pub.dev will serve them'
PUBLISHING = ('tool/api_docs.sh', 'tool/stage.sh', 'tool/pub_resolves.sh')

# These start first, as GitHub starts a matrix in its order and the longest job decides how long the run takes.
LONG = ['liquid_glass_design_ui', 'material_expressive_ui', 'neumorphism_ui', 'polariscope_ui', 'fluent2_design_ui',
        'frosted_ui', 'comic_ui', 'hologram_ui', 'streamline_ui', 'package_skills', 'ledger_ui', 'retro_desktop_ui']

# In how many parts the browser checks of the documentation's examples run.
EXAMPLES = 8

# Up to so many design systems, the documentation is built with their previews alone.
FEW = 8

# In how many parts Stint's tests run, those of every edition.
STINT = 15

# A change to one of these can break every package.
WORKSPACE = re.compile(r'(pubspec\.yaml|analysis_options\.yaml)$')

# What a package's tests read besides its own folder. None reads the pictures of a README.
SHARED = ['packages/ui_core', 'packages/ui_core_test', 'pubspec.yaml', 'analysis_options.yaml']
PICTURES = ':(exclude,glob)packages/*/screenshots/**'

# What the documentation and Stint are built from.
SITE = ['site', 'packages', 'pubspec.yaml', PICTURES, ':(exclude,glob)packages/*/test/**',
        ':(exclude,glob)packages/*/CHANGELOG.md', ':(exclude,glob)packages/*/lib/fix_data/**']
# What Liquid Glass sets between Flutter's engine and WebGL, and the shaders it does that for.
AHEAD = re.compile(r'packages/liquid_glass_design_ui/(assets/programs_ahead\.js$|lib/src/ahead\w*\.dart$|shaders/)')
CORE = re.compile(r'(packages/ui_core(_test)?|tool/ui_core_review)/')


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

    def everything(self):
        self.packages.update(self.repository.folders)
        self.site = self.newest = True

    def named(self, names):
        for name in names:
            if name == 'site':
                self.site = True
            elif name == 'packages':
                self.packages.update(self.repository.folders)
            elif name == 'published':
                self.published.update(self.repository.published)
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
                self.newest = self.newest or bool(AHEAD.match(file))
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
            for part in range(parts):
                label = f'{name} ({part + 1}/{parts})' if parts > 1 else name
                packages.append({'package': name, 'dir': self.repository.folders[name], 'shard': part, 'shards': parts,
                                 'label': label + SHORT if short else label,
                                 'tests': '--exclude-tags sweep' if short else ''})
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
                # Frosted's examples take as long as those of twelve others (site/tool/browser_check.mjs).
                parts = 3 if 'frosted' in some else 1
                name, looks = 'pages of ' + ', '.join(some), '--looks ' + ','.join(some)
                previews += [{'name': f'{name} ({part}/{parts})' if parts > 1 else name,
                              'examples': f'{looks} --share {part}/{parts}',
                              **(dict.fromkeys(['pages', 'presets', 'neighbours'], looks) if part == 1 else {})}
                             for part in range(1, parts + 1)]
            # A job for two editions; Liquid Glass alone takes two.
            editions = [systems[system] for system in chosen]
            parts = max((len(editions) + 1) // 2, 2 if 'liquid_glass' in chosen else 1)
            stint = [{'name': ', '.join(editions) + (f' ({part}/{parts})' if parts > 1 else ''),
                      'run': f"--part {part}/{parts} {' '.join(editions)}"} for part in range(1, parts + 1)]
        # On a Mac, of which GitHub has few: the latest Flutter only where it can tell something new. An empty one is the latest.
        webkit = ['3.47.0', ''] if self.newest else ['3.47.0'] if 'liquid_glass_design_ui' in self.packages else []
        published = sorted((self.packages | self.published) & self.repository.published)
        return {'packages': packages, 'published': ' '.join(published), 'previews': previews, 'apps': apps, 'stint': stint,
                'webkit': webkit, 'analysis': self.analysis and not self.packages >= set(self.repository.folders)}


def github(path):
    repository = os.environ.get('GITHUB_REPOSITORY') or re.search(
        r'github\.com[:/](.+?)(\.git)?$', git('remote', 'get-url', 'origin').strip())[1]
    request = urllib.request.Request(
        f"{os.environ.get('GITHUB_API_URL', 'https://api.github.com')}/repos/{repository}/{path}",
        headers={'Accept': 'application/vnd.github+json', 'Authorization': f"Bearer {os.environ['GITHUB_TOKEN']}"})
    for attempt in range(4):
        try:
            with urllib.request.urlopen(request, timeout=30) as answer:
                return json.load(answer)
        except urllib.error.HTTPError as error:
            if error.code < 500 or attempt == 3:
                raise
            time.sleep(5 * 2 ** attempt)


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


def flutter(commit):
    return re.findall(r'flutter-version: (\S+)', git('show', f'{commit}:.github/workflows/ci.yaml'))


def runs_with(paths):
    """The latest runs that had the code of HEAD in [paths], and its Flutter: each one's commit, and its jobs with whether
    they passed."""
    for run in github('actions/workflows/ci.yaml/runs?per_page=30')['workflow_runs']:
        commit = run['head_sha']
        # A pull request is tested merged with its base, which is another commit than the run names.
        if run['event'] != 'pull_request' and known(commit) and same_code(commit, paths) and set(flutter(commit)) == set(flutter('HEAD')):
            yield commit, {job['name']: job['conclusion'] == 'success' for job in jobs_of(run['id'])}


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


def site_tested():
    """Whether a run has passed the whole documentation and every edition of Stint with the code they have at HEAD."""
    return any('Docs pages keep their rows, their focus and their settings' in jobs and
               all(green for name, green in jobs.items() if name.startswith(('Docs ', 'Stint, ')))
               for _, jobs in runs_with(SITE))


def changed_since(before):
    """The files changed since the commit [before], or None if that is unknown (a new branch, a base that is gone)."""
    return git('diff', '--name-only', before, 'HEAD').splitlines() if before and known(before) else None


def main():
    pick = Pick(Repository())
    event = os.environ.get('GITHUB_EVENT_NAME')
    if sys.argv[1:2] == ['--untested']:
        print('\n'.join(sorted(untested(pick.repository, sys.argv[2:]))))
        return
    if len(sys.argv) > 1:
        pick.changed(sys.argv[1:])
    elif event == 'workflow_dispatch':
        names = os.environ.get('ONLY', 'all').replace(' ', '')
        if names in ('', 'all'):
            pick.everything()
            pick.whole.update(pick.packages)
        else:
            pick.named(filter(None, names.split(',')))
    elif event == 'schedule':
        pick.site = pick.newest = True
    elif event == 'pull_request':
        pick.changed(git('diff', '--name-only', f"origin/{os.environ['BASE']}...HEAD").splitlines())
    else:
        files = changed_since(os.environ.get('BEFORE'))
        pick.everything() if files is None else pick.changed(files)
        pick.packages = untested(pick.repository, pick.packages, short=True)
        pick.analysis = pick.analysis and 'ui_core' in pick.packages
        pick.newest = pick.newest and 'liquid_glass_design_ui' in pick.packages
        pick.site = pick.site and not site_tested()

    jobs = pick.jobs()
    lines = [f"Packages: {', '.join(job['label'] for job in jobs['packages']) or 'none'}",
             f"API docs and archives: {jobs['published'] or 'none'}",
             f"Documentation: {'; '.join(job['name'] for job in jobs['previews']) or 'none'}",
             f"Stint: {'; '.join(job['name'] for job in jobs['stint']) or 'none'}",
             f"Shaders ahead in WebKit: {', '.join(version or 'latest stable' for version in jobs['webkit']) or 'none'}",
             f"Every package analyzed: {'yes' if jobs['analysis'] else 'no'}"]
    print('\n'.join(lines))
    if 'GITHUB_OUTPUT' in os.environ:
        with open(os.environ['GITHUB_OUTPUT'], 'a', encoding='utf-8') as output:
            for name, value in jobs.items():
                output.write(f"{name}={value if isinstance(value, str) else json.dumps(value, separators=(',', ':'))}\n")
        with open(os.environ['GITHUB_STEP_SUMMARY'], 'a', encoding='utf-8') as summary:
            summary.write('\n'.join('- ' + line for line in lines) + '\n')


if __name__ == '__main__':
    main()
