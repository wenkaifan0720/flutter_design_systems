# Work mark: `GlassWorkMark`

A work mark says how a piece of work stands: waiting, working, needs you, paused, done or failed. It is small enough for a list row, a timeline, a button or a tag.

**Use it** where several things go on beside each other, such as files being sent.

**Use instead:**

- [`GlassProgressBar`](linear-progress.md) when it is known how much is left.
- [`GlassEmptyState`](status-view.md) when a part of the page could not be shown.
- [`GlassTag`](tag.md) for a state that isn’t work, such as Draft or Paid.

## How it is made

`GlassWorkMark(…)`

- `required RawWorkState state`: Where the work stands.
- `double? size`: How wide it is at the usual size of text, with which it grows; when null 20, or 16 with a Mac's sizes (`GlassDevice`).
- `String? semanticLabel`: What a screen reader hears; the state in words when null, and nothing when empty, for a mark beside words that say it.
- `Brightness? brightness`: Light or dark; null follows the platform.

## Its pieces

`RawWorkState`: `waiting`, `working`, `needsYou`, `paused`, `done`, `failed`

Used with it: [`GlassButton`](button.md), [`GlassListRow`](list-row.md), [`GlassListSection`](grouped-list.md).

## Watch an upload

One file is done, one failed and one waits. Try the failed one again and watch its mark change.

```dart
import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class WatchUpload extends StatefulWidget {
  const WatchUpload({super.key});

  @override
  State<WatchUpload> createState() => _WatchUploadState();
}

class _WatchUploadState extends State<WatchUpload> {
  Timer? upload;
  RawWorkState chapter = RawWorkState.failed;

  void tryAgain() {
    setState(() => chapter = RawWorkState.working);
    upload = Timer(
      const Duration(seconds: 2),
      () => setState(() => chapter = RawWorkState.done),
    );
  }

  @override
  void dispose() {
    upload?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          GlassListSection(
            children: [
              const GlassListRow(
                leading: GlassWorkMark(state: RawWorkState.done),
                title: Text('cover.jpg'),
              ),
              GlassListRow(
                leading: GlassWorkMark(state: chapter),
                title: const Text('chapter.pdf'),
              ),
              const GlassListRow(
                leading: GlassWorkMark(state: RawWorkState.waiting),
                title: Text('index.pdf'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          GlassButton(
            onPressed: chapter == RawWorkState.failed ? tryAgain : null,
            child: const Text('Try again'),
          ),
        ],
      ),
    ),
  );
}
```
