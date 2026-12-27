# Breadcrumbs in Backlit

Breadcrumbs show where a page lies and lead back to the levels above it.

**Use them** for a page several levels deep, such as a folder within folders.

**Use instead:**

- [Tree view](https://wenkaifan0720.github.io/flutter_design_systems/docs/tree-view/backlit.md) to show the other folders too.
- [Step progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/backlit.md) for the steps of a task.

Package: [`backlit_ui`](https://pub.dev/packages/backlit_ui), added with `flutter pub add backlit_ui`. Setup, styles and palettes: [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/backlit.md).

## Go up to a parent folder

```dart
import 'package:backlit_ui/backlit_ui.dart';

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
        BacklitBreadcrumb(
          crumbs: [
            BacklitCrumb(
              label: 'Files',
              onPressed: inDrafts
                  ? () => setState(() => inDrafts = false)
                  : null,
            ),
            if (inDrafts) const BacklitCrumb(label: 'Drafts'),
          ],
        ),
        const SizedBox(height: 12),
        if (inDrafts)
          const Text('Drafts folder')
        else
          BacklitButton(
            onPressed: () => setState(() => inDrafts = true),
            child: const Text('Open Drafts'),
          ),
      ],
    ),
  );
}

void main() => runApp(
  const BacklitApp(
    home: Center(child: VisitParent()),
  ),
);
```

## Parameters

- `crumbs`: The path, from the top to the current page: each a `BacklitCrumb` with a label and, for a parent, `onPressed`.
- `semanticLabel`: Names the trail for a screen reader.

API: [BacklitBreadcrumb](https://pub.dev/documentation/backlit_ui/latest/backlit_ui/BacklitBreadcrumb-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to an ancestor and activate it. Once at Files, use Open Drafts to return.
- **Screen readers.** Read the path in order, then inspect which crumbs are links and which identify the current location.
- **Direction and type.** Compare the order and separators in RTL. At 200% text, try both the full trail and its shorter parent view.
