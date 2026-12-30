# Stint

Stint follows a five-person design studio through a work week. Each design system opens the same forty tasks, three projects, comments and two weeks of time entries on Friday, November 20, 2026. Edits last for the running session.

To build Stint in another design system, follow the [contributor guide](CONTRIBUTING.md).

Each folder here is an app of the site's workspace: `stint_core` holds the model, the words and the shared pages, the others
Stint in one design system each. The [documentation site](../README.md) shows them all.

## Run and check

Every other guide leads here. From `site/`, once: `flutter pub get`. Then, from the folder of a design system:

```sh
flutter run -d chrome
flutter test
```

The tests of a design system are one file, `test/stint_test.dart`; `flutter test --plain-name "walk:"` runs one of its
parts. [What they ask](CONTRIBUTING.md#the-shared-checks).

This is what GitHub runs in shares whenever `site/` changes: strict analysis, the tests of `stint_core` and of every design
system, what is asked of all of them alike, and the tests of the examples. After a change to one design system, name it.

```sh
bash site/tool/stint_gate.sh
bash site/tool/stint_gate.sh gloss_ui
```

The page round the app, its settings and the drawn phone are checked in a browser, on the built site
([how](../CONTRIBUTING.md#check-the-site)).

What no test sees, look at yourself, at 390, 800 and 1440, light and dark, in English and Arabic, at 100% and 200% text:

- By keyboard alone: open and close a menu, find something with Ctrl/Cmd–K, change a task and save it.
- With a screen reader: names, choices, the figures of a chart, what is wrong with a field.
- Search for something that isn't there. Filter, sort, pick several tasks, delete them and take it back.
- Change a task on a phone, make the window wide, then save. Enter time, and see the week and its total follow.
- `?page=tasks&state=error` and Retry; `state=empty`; `state=loading`.
- Another language, another appearance, both answers to Sign out.

## Embedding an edition

A host app, such as the docs site’s examples app, can load each edition separately. This example uses path dependencies on `stint_core`, `stint_minimal` and `stint_appliance`. The standalone web entry points use the same deferred loading path.

```dart
import 'package:flutter/widgets.dart';
import 'package:stint_appliance/stint_appliance.dart' deferred as appliance;
import 'package:stint_core/stint_core.dart';
import 'package:stint_minimal/stint_minimal.dart' deferred as minimal;

Future<Widget> openStudy(String look, StintLaunch launch) async {
  switch (look) {
    case 'minimal_ui':
      await minimal.loadLibrary();
      return minimal.openStintMinimal(launch);
    case 'appliance_ui':
      await appliance.loadLibrary();
      return appliance.openStintAppliance(launch);
    default:
      throw ArgumentError.value(look, 'look');
  }
}
```

For a preview, pass `StintLaunch.fromUri(uri)` or construct a `StintLaunch`. The standalone app accepts URLs such as `/?page=detail&theme=night&lang=zh&scale=2` and `/#/tasks?state=error`. To share one set of preferences between several apps, or to change them while an app runs, give each launch `launch.sharing(settings)`: the app reads and writes that `StintSettings` and leaves it to its owner to dispose.

| Parameter | Values |
| --- | --- |
| `page` | `today`, `tasks`, `detail`, `comments`, `projects`, `project`, `team`, `time`, `report`, `assistant`, `settings`. `project` opens the field guide's page. Material and Cupertino have no report and open `time`. They and Liquid Glass have no assistant and open `today`. |
| `brightness` or `theme` | `system`, `day`, `night` |
| `lang` | `en`, `ar`, `zh`, `es`. Any other opens English. |
| `dir` | `rtl` opens Arabic, kept for older links |
| `scale` | 1 to 2, or omit to follow the platform |
| `density` | `standard`, `compact` |
| `preset` | A shipped style ID from the edition’s Style menu, or `default` |
| `palette` | A palette ID from the edition’s Palette menu, or `preset` for the style’s own colours. Older links may use `accent`. |
| `state` | `empty` starts an empty workspace, `error` fails the first read so Retry can recover, `loading` delays reads for three seconds |
| `a11y` | `1` enables Flutter web semantics at startup |
| `photo` | `1` lays a photograph under Liquid Glass's chats, to see the glass over one |

The docs site's Stint page adds four settings it applies around the app, not through `StintLaunch`: `motion=reduce` turns animations off, `bold=1` asks for bold text, `targets=1` outlines each tap target against the device's minimum size, and `reader=1` outlines each screen-reader stop with what it announces. The page changes all of them, and the four above, in the running app without reloading it.

The command palette opens with Ctrl/Cmd–K. Ctrl/Cmd–S saves the open task. The Tasks menu supports individual or bulk actions. A delete notification restores the affected tasks with Undo.
