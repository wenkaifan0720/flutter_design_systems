# Breadcrumbs: `HologramBreadcrumb`

Breadcrumbs show where a page lies and lead back to the levels above it.

**Use them** for a page several levels deep, such as a folder within folders.

**Use instead:**

- [`HologramTreeView`](tree-view.md) to show the other folders too.
- [`HologramStepProgress`](step-progress.md) for the steps of a task.

## How it is made

`HologramBreadcrumb(…)`

- `required List<HologramCrumb> crumbs`: The steps, from the top.

## Its pieces

`HologramCrumb(…)`: A step of a `HologramBreadcrumb`.

- `required String label`: The name.
- `VoidCallback? onPressed`: Goes back to this page; null for the current one.

Used with it: [`HologramButton`](button.md).

## Go up to a parent folder

You are in Drafts. Choose Files to go up to that folder, then open Drafts again.

```dart
import 'package:hologram_ui/hologram_ui.dart';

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
        HologramBreadcrumb(
          crumbs: [
            HologramCrumb(
              label: 'Files',
              onPressed: inDrafts
                  ? () => setState(() => inDrafts = false)
                  : null,
            ),
            if (inDrafts) const HologramCrumb(label: 'Drafts'),
          ],
        ),
        const SizedBox(height: 12),
        if (inDrafts)
          const Text('Drafts folder')
        else
          HologramButton(
            onPressed: () => setState(() => inDrafts = true),
            child: const Text('Open Drafts'),
          ),
      ],
    ),
  );
}
```
