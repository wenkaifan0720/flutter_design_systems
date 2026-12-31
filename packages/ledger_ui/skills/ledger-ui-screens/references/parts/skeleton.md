# Skeleton: `LedgerSkeleton`

A skeleton shows the shape of content that is still loading.

**Use it** for a page or a list that takes longer than a moment.

**Use instead:**

- [`LedgerProgressRing`](circular-progress.md) for a task people started.
- [`LedgerEmptyState`](empty-state.md) when there is nothing to load yet.
- [`LedgerErrorState`](status-view.md) when loading failed.

## How it is made

`LedgerSkeleton(…)`

- `int lines = 3`: How many lines there are.
- `bool avatar = false`: Whether there is a circle before them, as for an avatar.

Has to be true: `lines > 0`.

Used with it: [`LedgerButton`](button.md).

## Load file details

Choose Show details, and the name of a file and its owner take the place of the grey shapes. Choose Reload to see the shapes again.

```dart
import 'package:ledger_ui/ledger_ui.dart';

class LoadFileDetails extends StatefulWidget {
  const LoadFileDetails({super.key});
  @override
  State<LoadFileDetails> createState() => _LoadFileDetailsState();
}

class _LoadFileDetailsState extends State<LoadFileDetails> {
  bool loading = true;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 280),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 10,
      children: [
        if (loading) ...[
          const Text('Loading file details'),
          const LedgerSkeleton(lines: 2),
        ] else ...[
          const Text('Planning notes'),
          const Text('Owner: Mara Chen'),
        ],
        LedgerButton(
          Text(loading ? 'Show details' : 'Reload'),
          onPressed: () => setState(() => loading = !loading),
        ),
      ],
    ),
  );
}
```
