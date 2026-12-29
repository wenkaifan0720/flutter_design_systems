# Breadcrumbs in HyperOS

Breadcrumbs show where a page lies and lead back to the levels above it.

**Use them** for a page several levels deep, such as a folder within folders.

**Use instead:**

- [Tree view](https://wenkaifan0720.github.io/flutter_design_systems/docs/tree-view/hyper.md) to show the other folders too.
- [Step progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/hyper.md) for the steps of a task.

Package: [`hyper_design_ui`](https://pub.dev/packages/hyper_design_ui), added with `flutter pub add hyper_design_ui`. Setup, styles and palettes: [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hyper.md).

## Go up to a parent folder

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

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
        HyperBreadcrumb(
          crumbs: [
            HyperCrumb(
              label: 'Files',
              onPressed: inDrafts
                  ? () => setState(() => inDrafts = false)
                  : null,
            ),
            if (inDrafts) const HyperCrumb(label: 'Drafts'),
          ],
        ),
        const SizedBox(height: 12),
        if (inDrafts)
          const Text('Drafts folder')
        else
          HyperButton(
            onPressed: () => setState(() => inDrafts = true),
            child: const Text('Open Drafts'),
          ),
      ],
    ),
  );
}

void main() => runApp(
  const HyperApp(
    home: Center(child: VisitParent()),
  ),
);
```

## Parameters

- `crumbs`: The path from the top level to the current page. Each `HyperCrumb` has a label; a parent also has `onPressed`.
- `semanticLabel`: The name of the path, for a screen reader.
- `style`: The text style and the padding of the links.

API: [HyperBreadcrumb](https://pub.dev/documentation/hyper_design_ui/latest/hyper_design_ui/HyperBreadcrumb-class.html)

## Shared behaviour

- **Keyboard and focus.** Each crumb that leads somewhere is a Tab stop, and Enter follows it. The page you are on is no link.
- **Screen readers.** The crumbs are read in order, from the top of the site to the page you are on.
- **Direction and type.** The trail runs from the reading start, and its separators turn with it. Where the whole trail doesn’t fit, some design systems leave out its middle or show the page above alone.
