# Breadcrumbs: `FrostedBreadcrumb`

Breadcrumbs show where a page sits within a hierarchy. Each ancestor leads back to a broader view and the last crumb names the current location.

## How it is made

`FrostedBreadcrumb(…)`

- `required List<FrostedBreadcrumbItem> items`: Path from the outermost folder to the current location.
- `String? semanticLabel`: What a screen reader calls the trail.

## Its pieces

`FrostedBreadcrumbItem(label, …)`

- `Widget label`: The step's words.
- `VoidCallback? onPressed`: Where a press goes; null for a step that is not a link.

Used with it: [`FrostedButton`](button.md).

## Go up to a parent folder

From Drafts, choose Files to return to its parent folder. Open Drafts again to restore the trail.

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
