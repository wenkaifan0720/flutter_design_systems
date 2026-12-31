# Breadcrumbs: `NothingBreadcrumb`

Breadcrumbs show where a page lies and lead back to the levels above it.

**Use them** for a page several levels deep, such as a folder within folders.

**Use instead:**

- [`NothingTree`](tree-view.md) to show the other folders too.
- [`NothingStepProgress`](step-progress.md) for the steps of a task.

## How it is made

`NothingBreadcrumb(…)`

- `required List<NothingCrumb> crumbs`: The steps, the current page last.
- `String? semanticLabel`: The name for a screen reader.

## Its pieces

`NothingCrumb(…)`: A step of a `NothingBreadcrumb`.

- `required String label`: Its label.
- `VoidCallback? onPressed`: Called when pressed; null for the current page.

Used with it: [`NothingButton`](button.md).

## Go up to a parent folder

You are in Drafts. Choose Files to go up to that folder, then open Drafts again.

```dart
import 'package:nothing_ui/nothing_ui.dart';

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
        NothingBreadcrumb(
          crumbs: [
            NothingCrumb(
              label: 'Files',
              onPressed: inDrafts
                  ? () => setState(() => inDrafts = false)
                  : null,
            ),
            if (inDrafts) const NothingCrumb(label: 'Drafts'),
          ],
        ),
        const SizedBox(height: 12),
        if (inDrafts)
          const Text('Drafts folder')
        else
          NothingButton(
            onPressed: () => setState(() => inDrafts = true),
            child: const Text('Open Drafts'),
          ),
      ],
    ),
  );
}
```
