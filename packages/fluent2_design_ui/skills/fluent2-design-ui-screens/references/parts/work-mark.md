# Work mark: `Fluent2StatusGlyph`

A work mark says how a piece of work stands: waiting, working, needs you, paused, done or failed. It is small enough for a list row, a timeline, a button or a tag.

**Use it** where several things go on beside each other, such as files being sent.

**Use instead:**

- [`Fluent2ProgressBar`](linear-progress.md) when it is known how much is left.
- [`Fluent2StatusView`](status-view.md) when a part of the page could not be shown.
- [`Fluent2Tag`](tag.md) for a state that isn’t work, such as Draft or Paid.

## How it is made

`Fluent2StatusGlyph(status, …)`

- `Fluent2TaskStatus status`: The state of the task.
- `String? label`: The label after the icon; null shows the icon alone.
- `Fluent2StatusGlyphSize size = Fluent2StatusGlyphSize.medium`: The size.
- `String? semanticLabel`: The name for a screen reader; when null `label`, or else the state.

`Fluent2StatusGlyph.work(…)`: An icon for work that runs by itself, in the state `work`. Also takes `RawWorkState work`. Without `status`.

## Its pieces

`Fluent2StatusGlyphSize`: `small`, `medium`

`Fluent2TaskStatus`: `notStarted`, `inProgress`, `done`, `atRisk`, `blocked`, `cancelled`

`RawWorkState`: `waiting`, `working`, `needsYou`, `paused`, `done`, `failed`

Used with it: [`Fluent2Button`](button.md), [`Fluent2ButtonAppearance`](button.md), [`Fluent2ListItem`](list-row.md).

## Watch an upload

One file is done, one failed and one waits. Try the failed one again and watch its mark change.

```dart
import 'dart:async';

import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          const Fluent2ListItem(
            leading: Fluent2StatusGlyph.work(RawWorkState.done),
            title: Text('cover.jpg'),
          ),
          Fluent2ListItem(
            leading: Fluent2StatusGlyph.work(chapter),
            title: const Text('chapter.pdf'),
          ),
          const Fluent2ListItem(
            leading: Fluent2StatusGlyph.work(RawWorkState.waiting),
            title: Text('index.pdf'),
          ),
          Fluent2Button(
            appearance: Fluent2ButtonAppearance.primary,
            onPressed: chapter == RawWorkState.failed ? tryAgain : null,
            child: const Text('Try again'),
          ),
        ],
      ),
    ),
  );
}
```
