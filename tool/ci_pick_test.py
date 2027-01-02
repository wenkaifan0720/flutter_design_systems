#!/usr/bin/env python3
"""Tests what tool/ci_pick.py picks with packages=untested and on the newest Flutters: python3 tool/ci_pick_test.py

The runs, their jobs and what has changed since are made up here; the packages are those of the workspace."""
import contextlib
import io
import os
import unittest
from unittest import mock

import ci_pick
import tests_for
from ci_pick import ALL

OLD, NEW = 'the commit before', 'the last commit'


def releases(stable, beta):
    """Flutter's list of its releases, with these as the latest."""
    return {'current_release': {'stable': 's', 'beta': 'b'},
            'releases': [{'hash': 'b', 'channel': 'beta', 'version': beta},
                         {'hash': 's', 'channel': 'stable', 'version': stable},
                         # The same commit was a beta before, and there are older ones.
                         {'hash': 's', 'channel': 'beta', 'version': stable + '-0.3.pre'},
                         {'hash': 'o', 'channel': 'stable', 'version': '3.10.0'}]}


class Pick(unittest.TestCase):
    def setUp(self):
        self.repository = ci_pick.Repository()
        self.everything = ci_pick.Pick(self.repository)
        self.everything.everything()
        jobs = self.everything.jobs()
        self.all = {job['label']: True for job in jobs['packages']} | {
            'API docs': True, 'Archives': True,
            ci_pick.IN_WEBKIT: True} | {
            begin + job['name']: True for matrix, begin in ci_pick.DOCS.items() for job in jobs[matrix]}

    def pick(self, runs, changed, calls=None):
        """What is picked after [runs], each a commit with its jobs, the newest first, and the files [changed] since each
        commit. The files of [calls] are what tests_for says of any change of ui_core_test's checks."""
        def tests_for(files, before):
            answer = {}
            for file in files:
                folder = '/'.join(file.split('/')[:2])
                if file.startswith('packages/ui_core/lib/'):
                    return dict.fromkeys(self.repository.folders.values(), ALL)
                if file.startswith('packages/ui_core_test/lib/'):
                    answer |= calls
                elif file.endswith('CHANGELOG.md') or '/test/' in file:
                    answer.setdefault(folder, []).append(folder + '/test/of_it_test.dart')
                else:
                    answer[folder] = ALL
            return answer

        jobs = {commit: [{'name': name, 'conclusion': {True: 'success', False: 'failure'}.get(green, green)}
                         for name, green in jobs.items()] for commit, jobs in runs}
        pick = ci_pick.Pick(self.repository)
        with mock.patch.multiple(ci_pick, runs=lambda: [(commit, commit) for commit, _ in runs], jobs_of=jobs.get,
                                 changed_since=lambda commit: changed.get(commit, []), tests_for=tests_for,
                                 git=lambda *arguments: '{}'):
            ci_pick.Untested(self.repository).pick_into(pick)
        self.jobs = pick.jobs()
        self.left_out = pick.left_out
        self.docs, self.stint = ([job['name'] for job in self.jobs[matrix]] for matrix in ('previews', 'stint'))
        return [job['label'] for job in self.jobs['packages']]

    def stint_of(self, *editions):
        """The names of the jobs that Stint in these few [editions] takes."""
        parts, name = ci_pick.stint_parts(editions), ', '.join(editions)
        return [f'{name} ({part}/{parts})' for part in range(1, parts + 1)] if parts > 1 else [name]

    def test_nothing_runs_again_that_passed(self):
        self.assertEqual(self.pick([(NEW, self.all)], {}), [])
        self.assertEqual([self.jobs[of] for of in ('published', 'webkit', 'analysis')], ['', [], False])
        self.assertEqual(self.docs + self.stint, [])

    def test_a_package_runs_when_its_own_folder_has_changed(self):
        labels = self.pick([(NEW, self.all)], {NEW: ['packages/gloss_ui/lib/src/a.dart']})
        self.assertIn('gloss_ui', labels)
        self.assertEqual({label.split(' ')[0] for label in labels}, {'gloss_ui', 'package_skills', 'ui_core_review'})
        self.assertEqual(self.jobs['published'], 'gloss_ui')

    def test_it_runs_when_no_run_had_it(self):
        jobs = {name: green for name, green in self.all.items() if name != 'gloss_ui'}
        self.assertEqual(self.pick([(NEW, jobs)], {}), ['gloss_ui'])

    def test_a_changelog_brings_back_the_tests_that_read_it(self):
        self.assertEqual(self.pick([(NEW, self.all)], {NEW: ['packages/gloss_ui/CHANGELOG.md']}), ['some tests of gloss_ui'])
        job = self.jobs['packages'][0]
        self.assertEqual(job['files'], '--files packages/gloss_ui/test/of_it_test.dart')
        self.assertEqual(job['folders'], 'packages/gloss_ui packages/gloss_ui/example')
        self.assertEqual(self.jobs['published'], '')

    def test_ui_core_brings_back_its_stand_ins_and_names_the_others(self):
        labels = self.pick([(NEW, self.all)], {NEW: ['packages/ui_core/lib/src/a.dart']})
        names = {label.split(' ')[0].split(',')[0] for label in labels}
        self.assertLessEqual({'ui_core', 'ui_core_test', ci_pick.SKILL, *ci_pick.STAND_INS}, names)
        self.assertNotIn('gloss_ui', names)
        self.assertIn('gloss_ui', self.left_out)
        self.assertTrue(self.jobs['analysis'])

    def test_a_check_brings_back_what_calls_it(self):
        calls = {f'packages/{name}': [f'packages/{name}/test/calls_test.dart']
                 for name in ['gloss_ui', 'clay_ui', 'carbon_ui', 'sketch_ui', 'nothing_ui', 'we_design_ui']}
        labels = self.pick([(NEW, self.all)], {NEW: ['packages/ui_core_test/lib/a.dart']}, calls)
        some = [label.removeprefix(ci_pick.SOME).split(', ') for label in labels if label.startswith(ci_pick.SOME)]
        self.assertEqual(sorted(sum(some, [])), sorted(name.split('/')[1] for name in calls))
        self.assertLessEqual(max(map(len, some)), ci_pick.TOGETHER)
        self.assertEqual(self.left_out, set())

    def test_the_tests_of_ui_core_concern_it_alone(self):
        self.assertEqual(self.pick([(NEW, self.all)], {NEW: ['packages/ui_core/test/a_test.dart']}), ['some tests of ui_core'])

    def test_a_red_part_runs_again_alone_until_it_is_green(self):
        red = {**self.all, 'liquid_glass_design_ui (7/10)': False}
        again = 'liquid_glass_design_ui (7/10), again'
        self.assertEqual(self.pick([(NEW, red), (OLD, self.all)], {}), [again])
        self.assertEqual(self.pick([(NEW, {again: False}), (OLD, red)], {}), [again])
        self.assertEqual(self.pick([(NEW, {again: True}), (OLD, red)], {}), [])

    def test_a_red_package_runs_again_though_it_has_not_changed(self):
        red = {**self.all, 'gloss_ui': False}
        changed = {OLD: ['packages/ui_core_test/lib/a.dart']}
        self.assertIn('gloss_ui', self.pick([(NEW, red), (OLD, self.all)], changed, {}))

    def test_all_parts_run_again_when_the_red_one_was_dealt_otherwise(self):
        red = {**self.all, 'liquid_glass_design_ui (7/10)': False}
        labels = self.pick([(NEW, red)], {NEW: ['tool/test_package.dart']})
        self.assertEqual(len([label for label in labels if label.startswith('liquid_glass_design_ui')]), 10)

    def test_a_run_that_was_stopped_says_nothing(self):
        stopped = dict.fromkeys(self.all, 'cancelled')
        self.assertEqual(self.pick([(NEW, stopped), (OLD, self.all)], {}), [])

    def test_some_tests_that_passed_stand_for_the_change_before_them(self):
        calls = {'packages/gloss_ui': ['packages/gloss_ui/test/calls_test.dart']}
        changed = {OLD: ['packages/ui_core_test/lib/a.dart']}
        core = {label: True for label in self.all if of_core(label)}
        some = ci_pick.SOME + 'clay_ui, gloss_ui'
        self.assertNotIn(some, self.pick([(NEW, {**core, some: True}), (OLD, self.all)], changed, calls))
        self.assertEqual(self.pick([(NEW, {**core, some: True}), (OLD, self.all)], changed, calls), [])
        self.assertEqual(self.pick([(NEW, {**core, some: False}), (OLD, self.all)], changed, calls), ['some tests of gloss_ui'])

    def test_a_part_that_ran_again_had_no_api_docs(self):
        changed = {OLD: ['packages/liquid_glass_design_ui/lib/a.dart', 'packages/gloss_ui/lib/a.dart']}
        again = {'gloss_ui': True, 'liquid_glass_design_ui (7/10), again': True, 'API docs': True, 'Archives': True}
        self.pick([(NEW, again), (OLD, self.all)], changed)
        self.assertEqual(self.jobs['published'], 'liquid_glass_design_ui')

    def test_a_check_in_webkit_comes_back_when_it_was_red_or_its_files_changed(self):
        self.pick([(NEW, {**self.all, ci_pick.IN_WEBKIT: False}), (OLD, self.all)], {})
        self.assertEqual(self.jobs['webkit'], ['3.47.0'])
        self.pick([(NEW, self.all)], {NEW: ['packages/liquid_glass_design_ui/lib/a.dart']})
        self.assertEqual(self.jobs['webkit'], ['3.47.0'])

    def test_a_site_that_no_run_had_runs_whole(self):
        self.pick([(NEW, {name: green for name, green in self.all.items() if not name.startswith(('Docs', 'Stint'))})], {})
        everything = self.everything.jobs()
        self.assertEqual([self.jobs[matrix] for matrix in ci_pick.DOCS], [everything[matrix] for matrix in ci_pick.DOCS])

    def test_a_red_share_of_stint_runs_again_alone(self):
        red = {**self.all, f'Stint, every look (9/{ci_pick.STINT})': False}
        again = f'every look (9/{ci_pick.STINT}), again'
        self.pick([(NEW, red)], {})
        self.assertEqual((self.docs, self.stint), ([], [again]))
        self.assertEqual(self.jobs['stint'][0]['run'], f'--part 9/{ci_pick.STINT}')
        self.pick([(NEW, {'Stint, ' + again: True}), (OLD, red)], {})
        self.assertEqual(self.stint, [])
        # Dealt out by other times, it may hold what was green.
        self.pick([(NEW, red)], {NEW: [ci_pick.STINT_TIMES]})
        self.assertEqual(len(self.stint), ci_pick.STINT)

    def test_a_design_system_brings_back_its_pages_and_its_edition(self):
        for file in ['packages/gloss_ui/lib/src/a.dart', 'site/study/gloss_ui/lib/a.dart', 'site/look_pages/gloss.md',
                     'site/look_pages/gloss/coming-from-shiny-ui.md']:
            self.pick([(NEW, self.all)], {NEW: [file]})
            self.assertEqual((self.docs, self.stint), (['pages of gloss'], self.stint_of('gloss_ui')), file)
        for file in ['packages/gloss_ui/test/a_test.dart', 'packages/gloss_ui/CHANGELOG.md', 'packages/gloss_ui/README.md']:
            self.pick([(NEW, self.all)], {NEW: [file]})
            self.assertEqual((self.docs, self.stint), ([], []), file)

    def test_the_site_is_built_with_the_previews_of_what_runs(self):
        changed = {NEW: ['packages/gloss_ui/lib/src/a.dart', 'packages/clay_ui/lib/src/a.dart']}
        self.pick([(NEW, self.all)], changed)
        self.assertEqual(self.jobs['apps'], '--looks clay,gloss')
        self.pick([(NEW, {**self.all, f'Docs examples fit their frames and log no errors (1/{ci_pick.EXAMPLES})': False})], changed)
        self.assertEqual((len(self.docs), self.jobs['apps']), (2, ''))
        self.pick([(NEW, self.all)], {NEW: ['site/tool/generate.dart']})
        self.assertEqual(self.jobs['apps'], '')

    def test_its_pages_run_until_they_are_green(self):
        changed = {OLD: ['packages/gloss_ui/lib/src/a.dart']}
        # Which of the two was red the job doesn't say.
        for green, docs in [(True, []), (False, ['pages of clay, gloss'])]:
            jobs = {**self.all, 'Docs pages of clay, gloss': green, 'Stint, clay_ui, gloss_ui': True}
            jobs = {name: green for name, green in jobs.items() if '/' not in name or not name.startswith(('Docs', 'Stint'))}
            self.pick([(NEW, jobs), (OLD, self.all)], changed)
            self.assertEqual((self.docs, self.stint), (docs, []))

    def test_its_pages_run_again_when_a_run_was_stopped_before_all_their_parts(self):
        changed = {OLD: ['packages/frosted_ui/lib/src/a.dart', 'packages/liquid_glass_design_ui/lib/a.dart']}
        pages = [f'Docs pages of frosted, liquid_glass ({part}/3)' for part in range(1, 4)]
        stint = ['Stint, ' + name for name in self.stint_of('frosted_ui', 'liquid_glass_design_ui')]
        for last, runs_again in [('cancelled', True), (True, False)]:
            jobs = {**dict.fromkeys(pages + stint, True), pages[-1]: last, stint[-1]: last}
            self.pick([(NEW, jobs), (OLD, self.all)], changed)
            self.assertEqual([len(self.docs), len(self.stint)], [3, len(stint)] if runs_again else [0, 0])

    def test_each_check_of_its_pages_has_a_part(self):
        for system, parts in [('frosted', 3), ('gloss', 1)]:
            self.pick([(NEW, self.all)], {NEW: [f'packages/{system}_ui/lib/src/a.dart']})
            jobs = self.jobs['previews']
            self.assertEqual([job['examples'] for job in jobs], [f'--looks {system} --share {part}/{parts}' for part in range(1, parts + 1)])
            for check in ['pages', 'presets', 'neighbours']:
                self.assertEqual([job[check] for job in jobs if check in job], [f'--looks {system}'], check)
            # Nothing but its examples and Stint is left to the first of several.
            self.assertEqual(len(jobs[0]), 2 if parts > 1 else 5)

    def test_a_few_editions_take_as_many_jobs_as_their_tests_need(self):
        times = '# name page own asked\nanalysis - 200 0\nasked - 100 0\na_ui a 250 50\nb_ui b 200+200 50\nc_ui c 300+300+300 300\n'
        with mock.patch.multiple(ci_pick, read=lambda path: times, STINT_SECONDS=300):
            for some, parts in [(['a_ui'], 1), (['b_ui'], 2), (['a_ui', 'b_ui'], 2), (['c_ui'], 3), (['a_ui', 'c_ui'], 3)]:
                self.assertEqual(ci_pick.stint_parts(some), parts, some)

    def test_most_packages_stand_behind_the_checks_of_the_documentation(self):
        jobs = self.everything.jobs()
        turns = ci_pick.in_turn(jobs)
        self.assertEqual(len(turns['packages']), ci_pick.AT_ONCE)
        self.assertEqual(turns['packages'] + turns['packages_later'], jobs['packages'])
        # Without the documentation nothing is waited for.
        turns = ci_pick.in_turn(jobs | {'previews': []})
        self.assertEqual((turns['packages'], turns['packages_later']), (jobs['packages'], []))

    def test_each_part_of_a_few_editions_is_dealt_from_all_of_them(self):
        for some in [['liquid_glass_design_ui'], sorted(self.repository.systems.values())[:7]]:
            parts = ci_pick.stint_parts(some)
            self.assertGreater(parts, 1)
            self.pick([(NEW, self.all)], {NEW: [f'packages/{name}/lib/src/a.dart' for name in some]})
            self.assertEqual([job['run'].split(' ', 2)[:2] for job in self.jobs['stint']],
                             [['--part', f'{part}/{parts}'] for part in range(1, parts + 1)])
            for job in self.jobs['stint']:
                self.assertEqual(sorted(job['run'].split()[2:]), some)

    def test_what_every_page_is_made_from_brings_them_all_back(self):
        docs, stint = ci_pick.EXAMPLES + 2, ci_pick.STINT
        for file, jobs in {'site/study/stint_core/lib/a.dart': (docs, stint), 'site/tool/generate.dart': (docs, stint),
                           'site/tool/preview_fit_test.mjs': (docs, 0), 'site/tool/stint_gate.sh': (0, stint),
                           'site/examples/test/stint_fit_checks.dart': (0, stint), 'site/README.md': (0, 0),
                           'site/examples/test/menu_tab_test.dart': (0, 2), ci_pick.STINT_TIMES: (0, 0)}.items():
            self.pick([(NEW, self.all)], {NEW: [file]})
            self.assertEqual((len(self.docs), len(self.stint)), jobs, file)

    def test_a_version_has_one_run_of_everything(self):
        """Where all but one was green, what follows is that one and what has changed in its own folder, by name."""
        asked = ['gloss_ui', 'clay_ui', 'civic_ui', 'ui_core', 'ui_core_test']
        published = {'API docs': True, 'Archives': True}
        whole = (OLD, dict.fromkeys(asked, True) | {'civic_ui': False} | published)

        def left(runs, files):
            def same_code(commit, paths):
                return commit == NEW or not any(file.startswith(path) for file in files for path in paths)
            with mock.patch.multiple(ci_pick, runs_of_version=lambda: runs, same_code=same_code):
                return ci_pick.untested(self.repository, asked)

        self.assertEqual(left([whole], []), {'civic_ui'})
        self.assertEqual(left([whole], ['packages/clay_ui/lib/a.dart']), {'civic_ui', 'clay_ui'})
        mend = ['packages/ui_core/lib/a.dart']
        self.assertEqual(left([whole], mend), {'civic_ui', 'ui_core', 'ui_core_test'})
        again = (NEW, dict.fromkeys(['civic_ui', 'ui_core', 'ui_core_test'], True) | published)
        self.assertEqual(left([again, whole], mend), set())

    def test_a_run_of_another_version_counts_for_nothing(self):
        versions = {'HEAD': '3.2.0', NEW: '3.2.0', OLD: '3.1.0'}
        with mock.patch.multiple(ci_pick, runs=lambda: [(NEW, 1), (OLD, 2)], version_of_core=versions.get,
                                 jobs_of=lambda run: [{'name': 'gloss_ui', 'conclusion': 'success'}]):
            self.assertEqual([commit for commit, _ in ci_pick.runs_of_version()], [NEW])

    def test_words_and_pictures_ask_for_no_run(self):
        read = set(ci_pick.git('ls-files', '--', *ci_pick.reads('packages/gloss_ui')).splitlines())
        self.assertIn('packages/gloss_ui/lib/gloss_ui.dart', read)
        self.assertIn('packages/gloss_ui/pubspec.yaml', read)
        self.assertFalse([file for file in read if file.endswith('.md') or '/screenshots/' in file])
    def test_what_did_not_run_whole_counts_for_no_release(self):
        jobs = {'gloss_ui': True, 'liquid_glass_design_ui (7/10), again': True, 'some tests of clay_ui': True,
                'civic_ui, short': True, 'API docs': True, 'Archives': True}
        asked = ['gloss_ui', 'liquid_glass_design_ui', 'clay_ui', 'civic_ui']
        with mock.patch.multiple(ci_pick, runs_of_version=lambda: [(NEW, jobs)], same_code=lambda commit, paths: True):
            self.assertEqual(ci_pick.untested(self.repository, asked), set(asked) - {'gloss_ui'})

    def test_a_push_to_main_picks_nothing(self):
        said = io.StringIO()
        with mock.patch.dict(os.environ, {'GITHUB_EVENT_NAME': 'push'}), mock.patch('sys.argv', ['ci_pick.py']), \
                mock.patch.object(ci_pick, 'runs', lambda: []), contextlib.redirect_stdout(said):
            os.environ.pop('GITHUB_OUTPUT', None)
            ci_pick.main()
        self.assertEqual({line.split(': ')[1] for line in said.getvalue().splitlines()}, {'none', 'no'})

    def ahead(self, *names, stable='3.50.4', beta='3.52.0-0.2.pre'):
        """The jobs on the newest Flutters of a run by hand with [names]."""
        pick = ci_pick.Pick(self.repository)
        pick.named(names)
        with mock.patch.object(ci_pick, 'fetch', lambda address: releases(stable, beta)):
            self.jobs = pick.jobs()
        return self.jobs['ahead']

    def test_the_shared_checks_run_on_the_newest_flutters(self):
        jobs = self.ahead('newest')
        self.assertEqual([job for name, job in self.jobs.items() if job and name != 'ahead'], [])
        self.assertEqual({(job['flutter'], job['channel']) for job in jobs}, {('3.50.4', 'stable'), ('3.52.0-0.2.pre', 'beta')})
        # Every design system with the tests that call a check, on the beta those that stand for all, and the core packages with
        # all of theirs.
        everyone = set(self.repository.systems.values()) & set(self.repository.folders)
        for flutter, channel, systems in (('3.50.4', 'stable', everyone), ('3.52.0-0.2.pre', 'beta', set(ci_pick.STAND_INS))):
            its = [job for job in jobs if job['flutter'] == flutter]
            self.assertEqual(len(its), ci_pick.AHEAD_JOBS[channel])
            runs = {}
            for job in its:
                packages = [run.split(' ')[0] for run in job['runs'].split('\n')]
                self.assertEqual(job['name'], f"Flutter {flutter}: {', '.join(packages)}")
                runs |= {run.split(' ')[0]: run.split(' ')[1:] for run in job['runs'].split('\n')}
            everything = systems | {'ui_core', 'ui_core_test'}
            self.assertLessEqual(everything, set(runs))
            # The rest are packages that the documentation doesn't have yet.
            self.assertLessEqual(set(runs) - everything, set(self.repository.folders) - set(self.repository.systems.values()))
            self.assertEqual((runs['ui_core'], runs['ui_core_test']), ([], []))
            for system in systems:
                option, files = runs[system]
                self.assertEqual(option, '--files')
                self.assertEqual(set(files.split(',')), tests_for.callers(f'packages/{system}'))

    def test_a_beta_older_than_the_stable_is_left_out(self):
        for beta in ('3.50.0-0.3.pre', '3.49.0-0.1.pre'):
            self.assertEqual({job['channel'] for job in self.ahead('newest', stable='3.50.0', beta=beta)}, {'stable'})

    def test_no_other_run_asks_the_newest_flutters(self):
        self.assertEqual(self.ahead('gloss_ui', 'packages', 'published', 'site'), [])
        self.assertEqual(self.everything.jobs()['ahead'], [])

    def test_the_newest_flutters_count_for_nothing_else(self):
        names = [job['name'] for job in self.ahead('newest')]
        asked = ['gloss_ui', 'ui_core', 'ui_core_test']
        for green in (True, False):
            newest = dict.fromkeys(names, green)
            # A red one brings nothing back, and a green one stands for nothing that has not run.
            self.assertEqual(self.pick([(NEW, newest), (OLD, self.all)], {}), [])
            self.assertEqual(self.jobs['ahead'], [])
            self.assertIn('gloss_ui', self.pick([(NEW, newest)], {}))
            for jobs, left in (({**self.all, 'ui_core': True, **newest}, set()), (newest, set(asked))):
                with mock.patch.multiple(ci_pick, runs_of_version=lambda jobs=jobs: [(NEW, jobs)],
                                         same_code=lambda commit, paths: True):
                    self.assertEqual(ci_pick.untested(self.repository, asked), left)

    def test_all_asks_everything(self):
        pick = ci_pick.Pick(self.repository)
        pick.everything()
        pick.whole.update(pick.packages)
        jobs = pick.jobs()
        self.assertEqual({job['package'] for job in jobs['packages']}, set(self.repository.folders))
        self.assertFalse([job['label'] for job in jobs['packages'] if job['tests'] or job['files'] or ', ' in job['label']])
        self.assertEqual(jobs['published'].split(), sorted(self.repository.published))
        self.assertEqual([len(jobs['previews']), len(jobs['stint']), len(jobs['webkit'])],
                         [ci_pick.EXAMPLES + 2, ci_pick.STINT, 1])


def of_core(label):
    """Whether the job [label] tests what runs with every change of ui_core."""
    match = ci_pick.LABEL.fullmatch(label)
    return bool(match) and match[1] in {'ui_core', 'ui_core_test', 'ui_core_review', 'package_skills', ci_pick.SKILL,
                                       *ci_pick.STAND_INS}


if __name__ == '__main__':
    unittest.main()
