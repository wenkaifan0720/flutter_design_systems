# Breadcrumbs: `ComicBreadcrumb`

Breadcrumbs show where a page lies and lead back to the levels above it.

**Use them** for a page several levels deep, such as a folder within folders.

**Use instead:**

- [`ComicTreeView`](tree-view.md) to show the other folders too.
- [`ComicStepProgress`](step-progress.md) for the steps of a task.

## How it is made

`ComicBreadcrumb(items, …)`

- `List<ComicCrumb> items`: The pages, the current one last.
- `String? semanticLabel`: The name for a screen reader.

## Its pieces

`ComicCrumb(label, …)`: A page in a `ComicBreadcrumb`.

- `String label`: The page's name.
- `Widget? labelWidget`: The label as a widget, shown in place of `label`.
- `VoidCallback? onPressed`: Called when pressed; null for the current page, which is no link.

Used with it: [`ComicButton`](button.md).

## Go up to a parent folder

You are in Drafts. Choose Files to go up to that folder, then open Drafts again.

```dart
import 'package:comic_ui/comic_ui.dart';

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
        ComicBreadcrumb([
          ComicCrumb(
            'Files',
            onPressed: inDrafts ? () => setState(() => inDrafts = false) : null,
          ),
          if (inDrafts) const ComicCrumb('Drafts'),
        ]),
        const SizedBox(height: 12),
        if (inDrafts)
          const Text('Drafts folder')
        else
          ComicButton(
            child: Text('Open Drafts'),
            onPressed: () => setState(() => inDrafts = true),
          ),
      ],
    ),
  );
}
```
