# Breadcrumbs: `MinimalBreadcrumb`

Breadcrumbs show where a page lies and lead back to the levels above it.

**Use them** for a page several levels deep, such as a folder within folders.

**Use instead:**

- [`MinimalTreeView`](tree-view.md) to show the other folders too.
- [`MinimalStepProgress`](step-progress.md) for the steps of a task.

## How it is made

`MinimalBreadcrumb(…)`

- `required List<MinimalBreadcrumbItem> crumbs`: The steps; the last one is the current page.

## Its pieces

`MinimalBreadcrumbItem(label, …)`: A step of a `MinimalBreadcrumb`.

- `String label`: The label.
- `bool mono = false`: Whether the label is in Geist Mono, for an id.
- `VoidCallback? onPressed`: Called when pressed; null for a step that can't be pressed.

Used with it: [`MinimalButton`](button.md).

## Go up to a parent folder

You are in Drafts. Choose Files to go up to that folder, then open Drafts again.

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
        MinimalBreadcrumb(
          crumbs: [
            MinimalBreadcrumbItem(
              'Files',
              onPressed: inDrafts
                  ? () => setState(() => inDrafts = false)
                  : null,
            ),
            if (inDrafts) const MinimalBreadcrumbItem('Drafts'),
          ],
        ),
        const SizedBox(height: 12),
        if (inDrafts)
          const Text('Drafts folder')
        else
          MinimalButton(
            child: Text('Open Drafts'),
            onPressed: () => setState(() => inDrafts = true),
          ),
      ],
    ),
  );
}
```
