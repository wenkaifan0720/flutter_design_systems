# Breadcrumbs: `SpectrumBreadcrumbs`

Breadcrumbs show where a page lies and lead back to the levels above it.

**Use them** for a page several levels deep, such as a folder within folders.

**Use instead:**

- [`SpectrumTree`](tree-view.md) to show the other folders too.
- [`SpectrumStepProgress`](step-progress.md) for the steps of a task.

## How it is made

`SpectrumBreadcrumbs(…)`

- `required List<SpectrumCrumb> crumbs`: The pages, from the first page down to the current one.
- `SpectrumSize size = SpectrumSize.m`: The size of the text.
- `bool enabled = true`: Whether the links can be pressed.
- `String? semanticLabel`: The name for a screen reader.

## Its pieces

`SpectrumCrumb(…)`: A page in a `SpectrumBreadcrumbs`.

- `required String label`: The label.
- `VoidCallback? onPressed`: Called when pressed; null for the current page, which is no link.

`SpectrumSize`: `xs`, `s`, `m`, `l`, `xl`

Used with it: [`SpectrumButton`](button.md).

## Go up to a parent folder

You are in Drafts. Choose Files to go up to that folder, then open Drafts again.

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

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
        SpectrumBreadcrumbs(
          crumbs: [
            SpectrumCrumb(
              label: 'Files',
              onPressed: inDrafts
                  ? () => setState(() => inDrafts = false)
                  : null,
            ),
            if (inDrafts) const SpectrumCrumb(label: 'Drafts'),
          ],
        ),
        const SizedBox(height: 12),
        if (inDrafts)
          const Text('Drafts folder')
        else
          SpectrumButton(
            onPressed: () => setState(() => inDrafts = true),
            child: const Text('Open Drafts'),
          ),
      ],
    ),
  );
}
```
