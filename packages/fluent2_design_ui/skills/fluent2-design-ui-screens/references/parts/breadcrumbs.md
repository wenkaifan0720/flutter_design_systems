# Breadcrumbs: `Fluent2Breadcrumb`

Breadcrumbs show where a page lies and lead back to the levels above it.

**Use them** for a page several levels deep, such as a folder within folders.

**Use instead:**

- [`Fluent2Tree`](tree-view.md) to show the other folders too.
- [`Fluent2StepProgress`](step-progress.md) for the steps of a task.

## How it is made

`Fluent2Breadcrumb(…)`

- `required List<Fluent2BreadcrumbItem> items`: The pages, the current one last.
- `Fluent2BreadcrumbSize size = Fluent2BreadcrumbSize.medium`: The size.
- `int? maxDisplayedItems`: The most pages to show, the others are in the menu; as many as fit when null.
- `String? semanticLabel`: The name for a screen reader; "Breadcrumb" in the app's language when null.

## Its pieces

`Fluent2BreadcrumbItem(label, …)`: A page in a `Fluent2Breadcrumb`.

- `String label`: The label.
- `Widget? labelWidget`: Shown instead of `label`, which still names it for a screen reader.
- `VoidCallback? onPressed`: Called when pressed; null disables it.
- `Widget? icon`: An icon before `label`.

`Fluent2BreadcrumbSize`: `small`, `medium`, `large`

Used with it: [`Fluent2Button`](button.md).

## Go up to a parent folder

You are in Drafts. Choose Files to go up to that folder, then open Drafts again.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
        Fluent2Breadcrumb(
          items: [
            Fluent2BreadcrumbItem(
              'Files',
              onPressed: inDrafts
                  ? () => setState(() => inDrafts = false)
                  : null,
            ),
            if (inDrafts) const Fluent2BreadcrumbItem('Drafts'),
          ],
        ),
        const SizedBox(height: 12),
        if (inDrafts)
          const Text('Drafts folder')
        else
          Fluent2Button(
            onPressed: () => setState(() => inDrafts = true),
            child: Text('Open Drafts'),
          ),
      ],
    ),
  );
}
```
