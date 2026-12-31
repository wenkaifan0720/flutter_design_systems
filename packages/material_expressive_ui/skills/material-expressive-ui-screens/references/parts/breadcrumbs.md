# Breadcrumbs: `ExpressiveBreadcrumb`

Breadcrumbs show where a page lies and lead back to the levels above it.

**Use them** for a page several levels deep, such as a folder within folders.

**Use instead:**

- [`ExpressiveStepProgress`](step-progress.md) for the steps of a task.

## How it is made

`ExpressiveBreadcrumb(…)`

- `required List<ExpressiveBreadcrumbItem> items`: The steps, the current page last.
- `int maxShown = 4`: The most steps to show, at least 3.
- `String? semanticLabel`: The name for a screen reader; "Breadcrumbs" in the app's language when null.

Has to be true: `maxShown >= 3`.

## Its pieces

`ExpressiveBreadcrumbItem(label, …)`: A step of an `ExpressiveBreadcrumb`.

- `Widget label`: The label.
- `VoidCallback? onPressed`: Called when pressed.
- `Widget? icon`: An icon before the label; null for none.

Used with it: [`ExpressiveOutlinedButton`](buttons.md).

## Go up to a parent folder

You are in Drafts. Choose Files to go up to that folder, then open Drafts again.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
        ExpressiveBreadcrumb(
          items: [
            ExpressiveBreadcrumbItem(
              Text('Files'),
              onPressed: inDrafts
                  ? () => setState(() => inDrafts = false)
                  : null,
            ),
            if (inDrafts) const ExpressiveBreadcrumbItem(Text('Drafts')),
          ],
        ),
        const SizedBox(height: 12),
        if (inDrafts)
          const Text('Drafts folder')
        else
          ExpressiveOutlinedButton(
            child: Text('Open Drafts'),
            onPressed: () => setState(() => inDrafts = true),
          ),
      ],
    ),
  );
}
```
