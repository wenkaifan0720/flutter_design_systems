# Breadcrumbs in Cyberpunk

Breadcrumbs show where a page lies and lead back to the levels above it.

**Use them** for a page several levels deep, such as a folder within folders.

**Use instead:**

- [Tree view](https://wenkaifan0720.github.io/flutter_design_systems/docs/tree-view/cyberdeck.md) to show the other folders too.
- [Step progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/cyberdeck.md) for the steps of a task.

Package: [`cyberdeck_ui`](https://pub.dev/packages/cyberdeck_ui), added with `flutter pub add cyberdeck_ui`. Setup, styles and palettes: [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cyberdeck.md).

## Go up to a parent folder

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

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
        CyberdeckBreadcrumb(
          items: [
            CyberdeckBreadcrumbItem(
              label: Text('Files'),
              onPressed: inDrafts
                  ? () => setState(() => inDrafts = false)
                  : null,
            ),
            if (inDrafts) const CyberdeckBreadcrumbItem(label: Text('Drafts')),
          ],
        ),
        const SizedBox(height: 12),
        if (inDrafts)
          const Text('Drafts folder')
        else
          CyberdeckButton(
            onPressed: () => setState(() => inDrafts = true),
            child: const Text('Open Drafts'),
          ),
      ],
    ),
  );
}

void main() => runApp(
  const CyberdeckApp(
    home: Center(child: VisitParent()),
  ),
);
```

## Parameters

- `items`: The pages, the current one last.
- `separator`: What is between two pages; null shows an arrow.
- `style`: Its style, over `CyberdeckThemeData.breadcrumbStyle`: `padding` is around each page, and `iconSize` is for the arrow.

API: [CyberdeckBreadcrumb](https://pub.dev/documentation/cyberdeck_ui/latest/cyberdeck_ui/CyberdeckBreadcrumb-class.html)

## Shared behaviour

- **Keyboard and focus.** Each crumb that leads somewhere is a Tab stop, and Enter follows it. The page you are on is no link.
- **Screen readers.** The crumbs are read in order, from the top of the site to the page you are on.
- **Direction and type.** The trail runs from the reading start, and its separators turn with it. Where the whole trail doesn’t fit, some design systems leave out its middle or show the page above alone.
