# Breadcrumbs: `AntBreadcrumb`

Breadcrumbs show where a page lies and lead back to the levels above it.

**Use them** for a page several levels deep, such as a folder within folders.

**Use instead:**

- [`AntTree`](tree-view.md) to show the other folders too.
- [`AntSteps`](step-progress.md) for the steps of a task.

## How it is made

`AntBreadcrumb(…)`

- `required List<AntBreadcrumbItem> items`: The pages, starting with the first.
- `Widget? separator`: What is between two pages; a slash when null.
- `String? semanticLabel`: The name for a screen reader.

## Its pieces

`AntBreadcrumbItem(…)`: A page in an `AntBreadcrumb`.

- `required String label`: The label.
- `Widget? icon`: An icon before the label.
- `VoidCallback? onPressed`: Called when pressed; null for the current page, which is no link.
- `List<AntDropdownItem> menu = const []`: Other pages to choose from in a menu.

Used with it: [`AntButton`](button.md).

## Go up to a parent folder

You are in Drafts. Choose Files to go up to that folder, then open Drafts again.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
        AntBreadcrumb(
          items: [
            AntBreadcrumbItem(
              label: 'Files',
              onPressed: inDrafts
                  ? () => setState(() => inDrafts = false)
                  : null,
            ),
            if (inDrafts) const AntBreadcrumbItem(label: 'Drafts'),
          ],
        ),
        const SizedBox(height: 12),
        if (inDrafts)
          const Text('Drafts folder')
        else
          AntButton(
            onPressed: () => setState(() => inDrafts = true),
            child: const Text('Open Drafts'),
          ),
      ],
    ),
  );
}
```
