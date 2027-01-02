# Breadcrumbs: `MacOs9Breadcrumbs`

Breadcrumbs show where a page lies and lead back to the levels above it.

**Use them** for a page several levels deep, such as a folder within folders.

**Use instead:**

- [`MacOs9Tree`](tree-view.md) to show the other folders too.
- [`MacOs9StepProgress`](step-progress.md) for the steps of a task.

## How it is made

`MacOs9Breadcrumbs(…)`

- `required List<MacOs9Crumb> crumbs`: The pages, the outermost first.
- `String? semanticLabel`: What a screen reader calls the row.

## Its pieces

`MacOs9Crumb(…)`: One step of `MacOs9Breadcrumbs`.

- `required String label`: The page's name.
- `VoidCallback? onPressed`: Goes there.

Used with it: [`MacOs9Button`](button.md).

## Go up to a parent folder

You are in Drafts. Choose Files to go up to that folder, then open Drafts again.

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

class VisitParent extends StatefulWidget {
  const VisitParent({super.key});
  @override
  State<VisitParent> createState() => _VisitParentState();
}

class _VisitParentState extends State<VisitParent> {
  bool inDrafts = true;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 460),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        MacOs9Breadcrumbs(
          crumbs: [
            MacOs9Crumb(
              label: 'Files',
              onPressed: inDrafts
                  ? () => setState(() => inDrafts = false)
                  : null,
            ),
            if (inDrafts) const MacOs9Crumb(label: 'Drafts'),
          ],
        ),
        const SizedBox(height: 12),
        if (inDrafts)
          const Text('Drafts folder')
        else
          MacOs9Button(
            onPressed: () => setState(() => inDrafts = true),
            child: const Text('Open Drafts'),
          ),
      ],
    ),
  );
}
```
