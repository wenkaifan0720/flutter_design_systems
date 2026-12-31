# Breadcrumbs: `KeycapBreadcrumb`

Breadcrumbs show where a page lies and lead back to the levels above it.

**Use them** for a page several levels deep, such as a folder within folders.

**Use instead:**

- [`KeycapTree`](tree-view.md) to show the other folders too.
- [`KeycapStepProgress`](step-progress.md) for the steps of a task.

## How it is made

`KeycapBreadcrumb(…)`

- `required List<KeycapCrumb> crumbs`: The pages, from the first to this one.
- `String? semanticLabel`: The name for a screen reader; null uses a text in the user's language.

## Its pieces

`KeycapCrumb(label, …)`: A page in a `KeycapBreadcrumb`.

- `Widget label`: The label.
- `VoidCallback? onPressed`: Called when it is pressed; null for the page the user is on.
- `String? semanticLabel`: The name for a screen reader; null uses the text of `label`.

Used with it: [`KeycapButton`](button.md).

## Go up to a parent folder

You are in Drafts. Choose Files to go up to that folder, then open Drafts again.

```dart
import 'package:keycap_ui/keycap_ui.dart';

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
        KeycapBreadcrumb(
          crumbs: [
            KeycapCrumb(
              Text('Files'),
              onPressed: inDrafts
                  ? () => setState(() => inDrafts = false)
                  : null,
            ),
            if (inDrafts) const KeycapCrumb(Text('Drafts')),
          ],
        ),
        const SizedBox(height: 12),
        if (inDrafts)
          const Text('Drafts folder')
        else
          KeycapButton(
            onPressed: () => setState(() => inDrafts = true),
            child: const Text('Open Drafts'),
          ),
      ],
    ),
  );
}
```
