# Breadcrumbs: `NeumorphicBreadcrumb`

Breadcrumbs show where a page lies and lead back to the levels above it.

**Use them** for a page several levels deep, such as a folder within folders.

**Use instead:**

- [`NeumorphicTreeView`](tree-view.md) to show the other folders too.
- [`NeumorphicStepProgress`](step-progress.md) for the steps of a task.

## How it is made

`NeumorphicBreadcrumb(…)`

- `required List<NeumorphicCrumb> crumbs`: The pages, from the first to this one.

Has to be true: `crumbs.length > 0`.

## Its pieces

`NeumorphicCrumb(…)`: A page in a `NeumorphicBreadcrumb`.

- `required Widget label`: Its label.
- `VoidCallback? onPressed`: Called when it is pressed; null for the page the user is on.

Used with it: [`NeumorphicButton`](button.md).

## Go up to a parent folder

You are in Drafts. Choose Files to go up to that folder, then open Drafts again.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
        NeumorphicBreadcrumb(
          crumbs: [
            NeumorphicCrumb(
              label: Text('Files'),
              onPressed: inDrafts
                  ? () => setState(() => inDrafts = false)
                  : null,
            ),
            if (inDrafts) const NeumorphicCrumb(label: Text('Drafts')),
          ],
        ),
        const SizedBox(height: 12),
        if (inDrafts)
          const Text('Drafts folder')
        else
          NeumorphicButton(
            child: Text('Open Drafts'),
            onPressed: () => setState(() => inDrafts = true),
          ),
      ],
    ),
  );
}
```
