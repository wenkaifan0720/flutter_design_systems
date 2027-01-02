#!/usr/bin/env python3
"""Tests what tool/ci_pick.py picks: python3 tool/ci_pick_test.py

The runs, what has changed since and what is out are made up here; the packages are those of the workspace."""
import unittest
from unittest import mock

import ci_pick
from ci_pick import ANALYSIS, CORE, PAGES, STAND_INS

OLD, NEW = 'the commit before', 'the last commit'
OF_CORE = [ANALYSIS, *CORE, *STAND_INS]
OF_GLOSS = ['gloss_ui', 'gloss_ui' + PAGES]


class Pick(unittest.TestCase):
    def setUp(self):
        self.repository = ci_pick.Repository()
        self.runs, self.since, self.out = [], {}, {}
        for name, stand_in in {'runs': lambda: [(commit, number) for number, (commit, _) in enumerate(self.runs)],
                               'finished': lambda number: self.runs[number][1],
                               'changed_since': lambda commit: set(self.since.get(commit, [])),
                               'released': lambda: self.out, 'have': lambda *commits: list(commits),
                               'version': lambda name: '2.0.0', 'git': lambda *arguments, **_: self.diff}.items():
            patch = mock.patch.object(ci_pick, name, stand_in)
            patch.start()
            self.addCleanup(patch.stop)
        self.diff = ''

    def pick(self, *names, files=()):
        """The names of the jobs picked for a run by hand with [names], or for changed [files]."""
        pick = ci_pick.Pick(self.repository)
        if files:
            pick.changed(files)
            pick.beside(files)
        else:
            if 'untested' in names:
                pick.untested()
            pick.named(name for name in names if name != 'untested')
            pick.since_their_release()
        self.outputs, self.waiting = pick.outputs(), pick.waiting
        return [ANALYSIS] * self.outputs['analysis'] + [job['name'] for job in self.outputs['tests'] + self.outputs['pages']]

    def going_out(self, *names):
        """All but these have the version they have here on pub.dev."""
        self.out = {name: {'1.0.0': OLD} if name in names else {'2.0.0': NEW} for name in self.repository.folders}

    def test_a_design_system_has_two_jobs(self):
        self.assertEqual(self.pick('gloss_ui'), OF_GLOSS)
        self.assertEqual((self.outputs['only'], self.outputs['more']), ('packages/gloss_ui', []))
        self.assertEqual(self.pick('gloss'), ['gloss_ui' + PAGES])
        self.assertEqual(len(self.pick('liquid_glass_design_ui')), ci_pick.PARTS['liquid_glass_design_ui'] + 1)
        # Its JavaScript is built in one of them, as the documentation has it in WebAssembly alone.
        self.assertEqual([job['web'] for job in self.outputs['tests']].count(True), 1)
        self.pick('gloss_ui')
        self.assertEqual([job['web'] for job in self.outputs['tests']], [False])

    def test_ui_core_has_no_job_of_a_design_system_but_three_tests(self):
        for name in CORE:
            self.assertEqual(self.pick(name), OF_CORE)
            self.assertEqual(self.outputs['only'], '')
        self.assertEqual(self.pick('ui_core', 'gloss_ui'), [*OF_CORE, *OF_GLOSS])

    def test_after_one_green_run_a_package_goes_out(self):
        for name in ('ui_core', 'ui_core_test', 'gloss_ui', 'liquid_glass_design_ui'):
            self.runs = []
            self.assertTrue(self.repository.missing(name))
            self.runs = [(NEW, dict.fromkeys(self.pick(name), True))]
            self.assertEqual(self.repository.missing(name), [], name)

    def test_untested_is_ui_core_alone_and_then_what_goes_out(self):
        self.going_out(*CORE, 'gloss_ui')
        self.since = {NEW: ['clay_ui']}
        self.assertEqual(self.pick('untested'), OF_CORE)
        self.assertEqual(self.waiting, ['gloss_ui'])
        # Each of these runs, when it is green, is all that --untested asks for.
        self.runs = [(NEW, dict.fromkeys(OF_CORE, True))]
        self.assertEqual([self.repository.missing(name) for name in CORE], [[], []])
        self.assertEqual(self.pick('untested'), OF_GLOSS)
        self.runs += [(NEW, dict.fromkeys(OF_GLOSS, True))]
        self.assertEqual(self.repository.missing('gloss_ui'), [])
        self.assertEqual(self.pick('untested'), [])

    def test_a_red_job_runs_again_alone_until_it_is_green(self):
        self.going_out('gloss_ui')
        first = (OLD, {'gloss_ui': True, 'gloss_ui' + PAGES: False})
        self.runs = [first]
        self.assertEqual(self.pick('untested'), ['gloss_ui' + PAGES])
        self.runs = [(NEW, {'gloss_ui' + PAGES: True}), first]
        self.assertEqual(self.pick('untested'), [])

    def test_what_passed_counts_until_its_own_code_changes(self):
        self.runs = [(OLD, dict.fromkeys(OF_CORE + OF_GLOSS, True))]
        for changed, left in {'ui_core': ['ui_core'], 'ui_core_test': ['ui_core'], 'gloss_ui': ['gloss_ui'], 'clay_ui': []}.items():
            self.since = {OLD: [changed]}
            self.assertEqual([name for name in ('ui_core', 'gloss_ui') if self.repository.missing(name)], left, changed)

    def test_what_is_beside_runs_when_its_subject_has_changed(self):
        self.going_out()
        for name, file, more in [('liquid_glass_design_ui', 'packages/liquid_glass_design_ui/shaders/glass.frag', ['webkit']),
                                 ('liquid_glass_design_ui', 'packages/liquid_glass_design_ui/lib/src/ahead_web.dart', ['webkit']),
                                 ('liquid_glass_design_ui', 'packages/liquid_glass_design_ui/lib/src/button.dart', []),
                                 ('ui_core', 'tool/raw_canary/lib/raw_types.dart', ['raw_names']),
                                 ('ui_core', 'packages/ui_core_test/pubspec.yaml', ['lowest']),
                                 ('gloss_ui', 'packages/ui_core_test/pubspec.yaml', [])]:
            self.diff = file + '\n'
            self.pick(name)
            self.assertEqual(self.outputs['more'], more, file)
        self.diff = ''
        self.pick('webkit', 'newest')
        self.assertEqual((self.outputs['tests'], self.outputs['more']), ([], ['newest', 'webkit']))

    def test_a_pull_request_runs_what_it_changes(self):
        for file, jobs in {
                'packages/gloss_ui/lib/src/a.dart': OF_GLOSS, 'packages/ui_core_test/lib/a.dart': OF_CORE, 'pubspec.yaml': OF_CORE,
                'site/study/gloss_ui/lib/a.dart': OF_GLOSS[1:], 'site/look_pages/gloss/coming-from-shiny-ui.md': OF_GLOSS[1:],
                'site/examples/lib/components/button/gloss/save.dart': OF_GLOSS[1:],
                'site/tool/site.js': sorted(name + PAGES for name in STAND_INS), 'tool/ui_core_review/lib/a.dart': ['ui_core_review'],
                'packages/gloss_ui/skills/a/SKILL.md': ['package_skills'],
                **dict.fromkeys(['packages/gloss_ui/CHANGELOG.md', 'packages/gloss_ui/screenshots/a.png', 'site/README.md', 'README.md',
                                 '.github/workflows/ci.yaml', 'tool/ci_pick.py'], [])}.items():
            self.assertEqual(self.pick(files=[file]), jobs, file)


if __name__ == '__main__':
    unittest.main()
