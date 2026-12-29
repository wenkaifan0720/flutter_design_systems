# Breadcrumbs in IBM Carbon

Breadcrumbs show where a page lies and lead back to the levels above it.

**Use them** for a page several levels deep, such as a folder within folders.

**Use instead:**

- [Tree view](https://wenkaifan0720.github.io/flutter_design_systems/docs/tree-view/carbon.md) to show the other folders too.
- [Step progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/carbon.md) for the steps of a task.

Package: [`carbon_ui`](https://pub.dev/packages/carbon_ui), added with `flutter pub add carbon_ui`. Setup, styles and palettes: [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/carbon.md).

## Go up to a parent folder

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
        CarbonBreadcrumb(
          crumbs: [
            CarbonCrumb(
              label: 'Files',
              onPressed: inDrafts
                  ? () => setState(() => inDrafts = false)
                  : null,
            ),
            if (inDrafts) const CarbonCrumb(label: 'Drafts'),
          ],
        ),
        const SizedBox(height: 12),
        if (inDrafts)
          const Text('Drafts folder')
        else
          CarbonButton(
            onPressed: () => setState(() => inDrafts = true),
            child: const Text('Open Drafts'),
          ),
      ],
    ),
  );
}

void main() => runApp(
  const CarbonApp(
    home: Center(child: VisitParent()),
  ),
);
```

## Parameters

- `crumbs`: The pages, outermost first.
- `trailingSlash`: Whether a slash follows the last place too (Carbon's, unless `noTrailingSlash`).
- `style`: Overrides, over `CarbonThemeData.breadcrumbStyle`: the current page's text (`RawStyle.foregroundColor`, `RawStyle.textStyle`), the slashes' colour (`RawStyle.sideColor`) and the trail's padding (`RawStyle.padding`). The pages above are links, as `CarbonThemeData.linkStyle` draws them.

API: [CarbonBreadcrumb](https://pub.dev/documentation/carbon_ui/latest/carbon_ui/CarbonBreadcrumb-class.html)

## Shared behaviour

- **Keyboard and focus.** Each crumb that leads somewhere is a Tab stop, and Enter follows it. The page you are on is no link.
- **Screen readers.** The crumbs are read in order, from the top of the site to the page you are on.
- **Direction and type.** The trail runs from the reading start, and its separators turn with it. Where the whole trail doesn’t fit, some design systems leave out its middle or show the page above alone.
