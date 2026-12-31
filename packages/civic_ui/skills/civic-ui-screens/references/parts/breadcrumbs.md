# Breadcrumbs: `CivicBreadcrumbs`

Breadcrumbs show where a page lies and lead back to the levels above it.

**Use them** for a page several levels deep, such as a folder within folders.

**Use instead:**

- [`CivicTree`](tree-view.md) to show the other folders too.
- [`CivicStepIndicator`](step-progress.md) for the steps of a task.

## How it is made

`CivicBreadcrumbs(…)`

- `required List<CivicBreadcrumb> items`: The pages, from the first page of the service down.

## Its pieces

`CivicBreadcrumb(…)`: A page in a `CivicBreadcrumbs`.

- `required String label`: The label.
- `Widget? labelWidget`: Shown instead of `label`.
- `VoidCallback? onPressed`: Called when pressed; null for the current page, which is no link.
- `Uri? url`: The address of the page, for the browser and a screen reader.

Used with it: [`CivicButton`](button.md).

## Go up to a parent folder

You are in Drafts. Choose Files to go up to that folder, then open Drafts again.

```dart
import 'package:civic_ui/civic_ui.dart';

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
        CivicBreadcrumbs(
          items: [
            CivicBreadcrumb(
              label: 'Files',
              onPressed: inDrafts
                  ? () => setState(() => inDrafts = false)
                  : null,
            ),
            if (inDrafts) const CivicBreadcrumb(label: 'Drafts'),
          ],
        ),
        const SizedBox(height: 12),
        if (inDrafts)
          const Text('Drafts folder')
        else
          CivicButton(
            expand: false,
            onPressed: () => setState(() => inDrafts = true),
            child: Text('Open Drafts'),
          ),
      ],
    ),
  );
}
```
