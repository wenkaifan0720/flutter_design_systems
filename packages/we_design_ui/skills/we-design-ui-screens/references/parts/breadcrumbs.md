# Breadcrumbs: `WeBreadcrumb`

Breadcrumbs show where a page lies and lead back to the levels above it.

**Use them** for a page several levels deep, such as a folder within folders.

**Use instead:**

- [`WeTree`](tree-view.md) to show the other folders too.
- [`WeStepProgress`](step-progress.md) for the steps of a task.

## How it is made

`WeBreadcrumb(…)`

- `required List<WeCrumb> crumbs`: The pages, from the first page down to the current one.
- `String? semanticLabel`: The name for a screen reader.

## Its pieces

`WeCrumb(…)`: A page in a `WeBreadcrumb`.

- `required String label`: The label.
- `VoidCallback? onPressed`: Called when pressed; null for the current page, which is no link.

Used with it: [`WeButton`](button.md).

## Go up to a parent folder

You are in Drafts. Choose Files to go up to that folder, then open Drafts again.

```dart
import 'package:we_design_ui/we_design_ui.dart';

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
        WeBreadcrumb(
          crumbs: [
            WeCrumb(
              label: 'Files',
              onPressed: inDrafts
                  ? () => setState(() => inDrafts = false)
                  : null,
            ),
            if (inDrafts) const WeCrumb(label: 'Drafts'),
          ],
        ),
        const SizedBox(height: 12),
        if (inDrafts)
          const Text('Drafts folder')
        else
          WeButton(
            onPressed: () => setState(() => inDrafts = true),
            child: const Text('Open Drafts'),
          ),
      ],
    ),
  );
}
```
