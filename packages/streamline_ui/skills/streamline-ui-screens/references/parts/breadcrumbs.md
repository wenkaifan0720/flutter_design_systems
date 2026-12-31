# Breadcrumbs: `StreamlineBreadcrumb`

Breadcrumbs show where a page lies and lead back to the levels above it.

**Use them** for a page several levels deep, such as a folder within folders.

**Use instead:**

- [`StreamlineTree`](tree-view.md) to show the other folders too.
- [`StreamlineStepProgress`](step-progress.md) for the steps of a task.

## How it is made

`StreamlineBreadcrumb(…)`

- `required List<StreamlineCrumb> crumbs`: The pages, from the top one to the current one.
- `String? semanticLabel`: The name for a screen reader.

## Its pieces

`StreamlineCrumb(…)`: One page in a `StreamlineBreadcrumb`.

- `required String label`: The page's name.
- `VoidCallback? onPressed`: Opens the page; null for the last one, the current page.

Used with it: [`StreamlineButton`](button.md).

## Go up to a parent folder

You are in Drafts. Choose Files to go up to that folder, then open Drafts again.

```dart
import 'package:streamline_ui/streamline_ui.dart';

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
        StreamlineBreadcrumb(
          crumbs: [
            StreamlineCrumb(
              label: 'Files',
              onPressed: inDrafts
                  ? () => setState(() => inDrafts = false)
                  : null,
            ),
            if (inDrafts) const StreamlineCrumb(label: 'Drafts'),
          ],
        ),
        const SizedBox(height: 12),
        if (inDrafts)
          const Text('Drafts folder')
        else
          StreamlineButton(
            onPressed: () => setState(() => inDrafts = true),
            child: const Text('Open Drafts'),
          ),
      ],
    ),
  );
}
```
