# ui_core design skill

An agent skill for building a Flutter app's own design, neither Material nor
Cupertino, on [ui_core](https://pub.dev/packages/ui_core), and the app's
screens made of it: ui_core carries every part's behaviour, the design
paints it.

## Install

Copy this folder into your project's `.claude/skills/`, or into
`~/.claude/skills/` for every project:

```text
cp -R ui_core_design_system <your app>/.claude/skills/
```

The app depends on:

```text
flutter pub add ui_core:^3.0.0
flutter pub add flutter_localizations --sdk=flutter
flutter pub add 'dev:ui_core_test:^2.2.0' dev:leak_tracker_flutter_testing
```

## What is inside

| Path | What it is |
|---|---|
| `SKILL.md` | The workflow: the design's laws, its theme, its face, the parts the screens need, the screens, and the checks. |
| `references/contract.md` | How each kind of part is wired on ui_core 3.x, and the API each part is painted on. |
| `references/taste.md` | The rules a good design keeps, each with a check. |
| `references/examples.md` | Excerpts from published designs on ui_core. |

Written for ui_core 3.x and ui_core_test 2.2 or later, on Flutter 3.47 or later.

The repository keeps the skill's sample app and its evals in
[tool/skill_evals](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/tool/skill_evals): Tend, a small
plant-care app every Dart block in these pages is taken from (a test keeps them in step), and app-design briefs, a
rubric and a scorer for trying the skill on a fresh agent.
