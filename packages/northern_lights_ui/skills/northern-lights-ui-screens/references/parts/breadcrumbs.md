# Breadcrumbs: `AuroraBreadcrumb`

Breadcrumbs show where a page lies and lead back to the levels above it.

**Use them** for a page several levels deep, such as a folder within folders.

**Use instead:**

- [`AuroraTree`](tree-view.md) to show the other folders too.
- [`AuroraStepProgress`](step-progress.md) for the steps of a task.

## How it is made

`AuroraBreadcrumb(…)`

- `required List<AuroraCrumb> crumbs`: The steps, the current page last.
- `String? semanticLabel`: The name for a screen reader.

## Its pieces

`AuroraCrumb(…)`: A step of an `AuroraBreadcrumb`.

- `required String label`: Its label.
- `VoidCallback? onPressed`: Called when pressed; null for the current page.

Used with it: [`AuroraButton`](button.md).

## Go up to a parent folder

You are in Drafts. Choose Files to go up to that folder, then open Drafts again.

```dart
import 'package:northern_lights_ui/northern_lights_ui.dart';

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
        AuroraBreadcrumb(
          crumbs: [
            AuroraCrumb(
              label: 'Files',
              onPressed: inDrafts
                  ? () => setState(() => inDrafts = false)
                  : null,
            ),
            if (inDrafts) const AuroraCrumb(label: 'Drafts'),
          ],
        ),
        const SizedBox(height: 12),
        if (inDrafts)
          const Text('Drafts folder')
        else
          AuroraButton(
            onPressed: () => setState(() => inDrafts = true),
            child: const Text('Open Drafts'),
          ),
      ],
    ),
  );
}
```
