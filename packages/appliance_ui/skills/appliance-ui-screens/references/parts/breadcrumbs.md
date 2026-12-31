# Breadcrumbs: `ApplianceBreadcrumb`

Breadcrumbs show where a page lies and lead back to the levels above it.

**Use them** for a page several levels deep, such as a folder within folders.

**Use instead:**

- [`ApplianceTree`](tree-view.md) to show the other folders too.
- [`ApplianceStepProgress`](step-progress.md) for the steps of a task.

## How it is made

`ApplianceBreadcrumb(…)`

- `required List<ApplianceCrumb> crumbs`: The pages, from the top one to the current one.
- `String? semanticLabel`: The name for a screen reader; null uses `ApplianceLocalizations.breadcrumbLabel`, "Breadcrumb".

## Its pieces

`ApplianceCrumb(label, …)`: A page of an `ApplianceBreadcrumb`.

- `Widget label`: The label: a `Text` or any widget.
- `VoidCallback? onPressed`: Called when it is pressed; null for the current page.

Used with it: [`ApplianceButton`](button.md).

## Go up to a parent folder

You are in Drafts. Choose Files to go up to that folder, then open Drafts again.

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
        ApplianceBreadcrumb(
          crumbs: [
            ApplianceCrumb(
              Text('Files'),
              onPressed: inDrafts
                  ? () => setState(() => inDrafts = false)
                  : null,
            ),
            if (inDrafts) const ApplianceCrumb(Text('Drafts')),
          ],
        ),
        const SizedBox(height: 12),
        if (inDrafts)
          const Text('Drafts folder')
        else
          ApplianceButton(
            child: Text('Open Drafts'),
            onPressed: () => setState(() => inDrafts = true),
          ),
      ],
    ),
  );
}
```
