# Breadcrumbs in Art Deco

Breadcrumbs show where a page lies and lead back to the levels above it.

**Use them** for a page several levels deep, such as a folder within folders.

**Use instead:**

- [Tree view](https://wenkaifan0720.github.io/flutter_design_systems/docs/tree-view/lacquer.md) to show the other folders too.
- [Step progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/lacquer.md) for the steps of a task.

Package: [`lacquer_ui`](https://pub.dev/packages/lacquer_ui), added with `flutter pub add lacquer_ui`. Setup, styles and palettes: [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/lacquer.md).

## Go up to a parent folder

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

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
        LacquerBreadcrumb(
          crumbs: [
            LacquerCrumb(
              label: Text('Files'),
              onPressed: inDrafts
                  ? () => setState(() => inDrafts = false)
                  : null,
            ),
            if (inDrafts) const LacquerCrumb(label: Text('Drafts')),
          ],
        ),
        const SizedBox(height: 12),
        if (inDrafts)
          const Text('Drafts folder')
        else
          LacquerButton(
            onPressed: () => setState(() => inDrafts = true),
            child: const Text('Open Drafts'),
          ),
      ],
    ),
  );
}

void main() => runApp(
  const LacquerApp(
    home: Center(child: VisitParent()),
  ),
);
```

## Parameters

- `crumbs`: The pages, outermost first.

API: [LacquerBreadcrumb](https://pub.dev/documentation/lacquer_ui/latest/lacquer_ui/LacquerBreadcrumb-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to an ancestor and activate it. Once at Files, use Open Drafts to return.
- **Screen readers.** Read the path in order, then inspect which crumbs are links and which identify the current location.
- **Direction and type.** Compare the order and separators in RTL. At 200% text, try both the full trail and its shorter parent view.
