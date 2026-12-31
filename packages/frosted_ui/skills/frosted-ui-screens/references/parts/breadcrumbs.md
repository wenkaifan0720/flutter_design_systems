# Breadcrumbs: `FrostedBreadcrumb`

Breadcrumbs show where a page lies and lead back to the levels above it.

**Use them** for a page several levels deep, such as a folder within folders.

**Use instead:**

- [`FrostedTreeView`](tree-view.md) to show the other folders too.
- [`FrostedStepProgress`](step-progress.md) for the steps of a task.

## How it is made

`FrostedBreadcrumb(…)`

- `required List<FrostedBreadcrumbItem> items`: The steps.
- `String? semanticLabel`: Its name for a screen reader.

## Its pieces

`FrostedBreadcrumbItem(label, …)`: A step of a `FrostedBreadcrumb`.

- `Widget label`: The label.
- `VoidCallback? onPressed`: Called when it is pressed; null for a step that isn't a link.

Used with it: [`FrostedButton`](button.md).

## Go up to a parent folder

You are in Drafts. Choose Files to go up to that folder, then open Drafts again.

```dart
import 'package:frosted_ui/frosted_ui.dart';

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
        FrostedBreadcrumb(
          items: [
            FrostedBreadcrumbItem(
              Text('Files'),
              onPressed: inDrafts
                  ? () => setState(() => inDrafts = false)
                  : null,
            ),
            if (inDrafts) const FrostedBreadcrumbItem(Text('Drafts')),
          ],
        ),
        const SizedBox(height: 12),
        if (inDrafts)
          const Text('Drafts folder')
        else
          FrostedButton(
            onPressed: () => setState(() => inDrafts = true),
            child: Text('Open Drafts'),
          ),
      ],
    ),
  );
}
```
