# Breadcrumbs: `LacquerBreadcrumb`

Breadcrumbs show where a page lies and lead back to the levels above it.

**Use them** for a page several levels deep, such as a folder within folders.

**Use instead:**

- [`LacquerTree`](tree-view.md) to show the other folders too.
- [`LacquerStepProgress`](step-progress.md) for the steps of a task.

## How it is made

`LacquerBreadcrumb(…)`

- `required List<LacquerCrumb> crumbs`: The pages, the topmost first.

## Its pieces

`LacquerCrumb(…)`: A page in a `LacquerBreadcrumb`.

- `required Widget label`: The label.
- `VoidCallback? onPressed`: Called when pressed; null for the current page.

Used with it: [`LacquerButton`](button.md).

## Go up to a parent folder

You are in Drafts. Choose Files to go up to that folder, then open Drafts again.

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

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
        LacquerBreadcrumb(
          crumbs: [
            LacquerCrumb(
              label: Text('Files'),
              onPressed: inDrafts
                  ? () => setState(() => inDrafts = false)
                  : null,
            ),
            if (inDrafts) const LacquerCrumb(label: Text('Drafts')),
          ],
        ),
        const SizedBox(height: 12),
        if (inDrafts)
          const Text('Drafts folder')
        else
          LacquerButton(
            onPressed: () => setState(() => inDrafts = true),
            child: const Text('Open Drafts'),
          ),
      ],
    ),
  );
}
```
