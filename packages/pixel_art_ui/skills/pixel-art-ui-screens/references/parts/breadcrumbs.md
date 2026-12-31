# Breadcrumbs: `PixelBreadcrumb`

Breadcrumbs show where a page lies and lead back to the levels above it.

**Use them** for a page several levels deep, such as a folder within folders.

**Use instead:**

- [`PixelTree`](tree-view.md) to show the other folders too.
- [`PixelStepProgress`](step-progress.md) for the steps of a task.

## How it is made

`PixelBreadcrumb(…)`

- `required List<PixelCrumb> crumbs`: The pages, from the top one to the current one.

## Its pieces

`PixelCrumb(…)`: A page in a `PixelBreadcrumb`.

- `required String label`: Its label.
- `VoidCallback? onPressed`: Called when pressed; null for a page without a link.

Used with it: [`PixelButton`](button.md), [`PixelGapY`](page.md).

## Go up to a parent folder

You are in Drafts. Choose Files to go up to that folder, then open Drafts again.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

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
        PixelBreadcrumb(
          crumbs: [
            PixelCrumb(
              label: 'Files',
              onPressed: inDrafts
                  ? () => setState(() => inDrafts = false)
                  : null,
            ),
            if (inDrafts) const PixelCrumb(label: 'Drafts'),
          ],
        ),
        const PixelGapY(6),
        if (inDrafts)
          const Text('Drafts folder')
        else
          PixelButton(
            onPressed: () => setState(() => inDrafts = true),
            child: const Text('Open Drafts'),
          ),
      ],
    ),
  );
}
```
