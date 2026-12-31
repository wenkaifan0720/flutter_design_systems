# Circular progress: `SpectrumProgressCircle`

Circular progress shows in a small space that a task is running.

**Use it** for a wait of unknown length, beside the thing that is busy.

**Use instead:**

- [`SpectrumProgressBar`](linear-progress.md) when it is known how much is left.
- [`SpectrumSkeleton`](skeleton.md) for a whole part of the page that is loading.
- [`SpectrumGauge`](gauge.md) for a reading that isn’t a task.

## How it is made

`SpectrumProgressCircle(…)`

- `double? value`: How much is done, from 0 to 1; null when that isn't known.
- `SpectrumSize size = SpectrumSize.m`: The size: small is 16 wide, medium 32 and large 64; a quarter more for touch.
- `double? dimension`: The width, instead of that of `size`.
- `SpectrumStaticColor? staticColor`: White or black, for one on a picture or a coloured background.
- `String? semanticLabel`: The name for a screen reader; "Loading" in the app's language when null.

## Its pieces

`SpectrumSize`: `xs`, `s`, `m`, `l`, `xl`

`SpectrumStaticColor`: `white`, `black`

Used with it: [`SpectrumButton`](button.md).

## Sync a folder

Start the sync. It runs until you choose Finish sync.

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

class SyncFolder extends StatefulWidget {
  const SyncFolder({super.key});
  @override
  State<SyncFolder> createState() => _SyncFolderState();
}

class _SyncFolderState extends State<SyncFolder> {
  bool running = false;
  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 12,
    children: [
      if (running)
        const SpectrumProgressCircle(semanticLabel: 'Syncing folder'),
      Text(running ? 'Syncing folder' : 'Folder ready'),
      SpectrumButton(
        onPressed: () => setState(() => running = !running),
        child: Text(running ? 'Finish sync' : 'Start sync'),
      ),
    ],
  );
}
```
