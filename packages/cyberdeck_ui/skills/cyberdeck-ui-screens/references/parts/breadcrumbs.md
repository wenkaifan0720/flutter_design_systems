# Breadcrumbs: `CyberdeckBreadcrumb`

Breadcrumbs show where a page lies and lead back to the levels above it.

**Use them** for a page several levels deep, such as a folder within folders.

**Use instead:**

- [`CyberdeckTreeView`](tree-view.md) to show the other folders too.
- [`CyberdeckStepProgress`](step-progress.md) for the steps of a task.

## How it is made

`CyberdeckBreadcrumb(…)`

- `required List<CyberdeckBreadcrumbItem> items`: The pages, the current one last.
- `Widget? separator`: What is between two pages; null shows an arrow.

## Its pieces

`CyberdeckBreadcrumbItem(…)`: A page in a `CyberdeckBreadcrumb`.

- `required Widget label`: The label.
- `String? semanticLabel`: The name for a screen reader; null reads the `label`.
- `VoidCallback? onPressed`: Called when pressed; null for the current page.

Used with it: [`CyberdeckButton`](button.md).

## Go up to a parent folder

You are in Drafts. Choose Files to go up to that folder, then open Drafts again.

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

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
        CyberdeckBreadcrumb(
          items: [
            CyberdeckBreadcrumbItem(
              label: Text('Files'),
              onPressed: inDrafts
                  ? () => setState(() => inDrafts = false)
                  : null,
            ),
            if (inDrafts) const CyberdeckBreadcrumbItem(label: Text('Drafts')),
          ],
        ),
        const SizedBox(height: 12),
        if (inDrafts)
          const Text('Drafts folder')
        else
          CyberdeckButton(
            onPressed: () => setState(() => inDrafts = true),
            child: const Text('Open Drafts'),
          ),
      ],
    ),
  );
}
```
