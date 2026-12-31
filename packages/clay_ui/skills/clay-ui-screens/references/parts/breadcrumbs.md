# Breadcrumbs: `ClayBreadcrumb`

Breadcrumbs show where a page lies and lead back to the levels above it.

**Use them** for a page several levels deep, such as a folder within folders.

**Use instead:**

- [`ClayTree`](tree-view.md) to show the other folders too.
- [`ClayStepProgress`](step-progress.md) for the steps of a task.

## How it is made

`ClayBreadcrumb(…)`

- `required List<ClayCrumb> crumbs`: The pages, from the first to this one.

## Its pieces

`ClayCrumb(…)`: A page in a `ClayBreadcrumb`.

- `required Widget label`: Its label.
- `VoidCallback? onPressed`: Called when it is pressed; null for the page the user is on.

Used with it: [`ClayButton`](button.md).

## Go up to a parent folder

You are in Drafts. Choose Files to go up to that folder, then open Drafts again.

```dart
import 'package:clay_ui/clay_ui.dart';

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
        ClayBreadcrumb(
          crumbs: [
            ClayCrumb(
              label: Text('Files'),
              onPressed: inDrafts
                  ? () => setState(() => inDrafts = false)
                  : null,
            ),
            if (inDrafts) const ClayCrumb(label: Text('Drafts')),
          ],
        ),
        const SizedBox(height: 12),
        if (inDrafts)
          const Text('Drafts folder')
        else
          ClayButton(
            child: Text('Open Drafts'),
            onPressed: () => setState(() => inDrafts = true),
          ),
      ],
    ),
  );
}
```
