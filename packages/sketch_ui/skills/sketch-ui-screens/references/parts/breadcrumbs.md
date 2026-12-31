# Breadcrumbs: `SketchBreadcrumb`

Breadcrumbs show where a page lies and lead back to the levels above it.

**Use them** for a page several levels deep, such as a folder within folders.

**Use instead:**

- [`SketchTree`](tree-view.md) to show the other folders too.
- [`SketchStepProgress`](step-progress.md) for the steps of a task.

## How it is made

`SketchBreadcrumb(…)`

- `required List<SketchCrumb> crumbs`: The pages, from the first to this one.

## Its pieces

`SketchCrumb(…)`: A page in a `SketchBreadcrumb`.

- `required String label`: Its label.
- `VoidCallback? onPressed`: Called when it is pressed; null for the page the user is on.

Used with it: [`SketchButton`](button.md).

## Go up to a parent folder

You are in Drafts. Choose Files to go up to that folder, then open Drafts again.

```dart
import 'package:sketch_ui/sketch_ui.dart';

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
        SketchBreadcrumb(
          crumbs: [
            SketchCrumb(
              label: 'Files',
              onPressed: inDrafts
                  ? () => setState(() => inDrafts = false)
                  : null,
            ),
            if (inDrafts) const SketchCrumb(label: 'Drafts'),
          ],
        ),
        const SizedBox(height: 12),
        if (inDrafts)
          const Text('Drafts folder')
        else
          SketchButton(
            onPressed: () => setState(() => inDrafts = true),
            child: const Text('Open Drafts'),
          ),
      ],
    ),
  );
}
```
