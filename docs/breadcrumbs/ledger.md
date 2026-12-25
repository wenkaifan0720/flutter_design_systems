# Breadcrumbs in Ledger

Breadcrumbs show where a page lies and lead back to the levels above it.

**Use them** for a page several levels deep, such as a folder within folders.

**Use instead:**

- [Tree view](https://wenkaifan0720.github.io/flutter_design_systems/docs/tree-view/ledger.md) to show the other folders too.
- [Step progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/ledger.md) for the steps of a task.

Package: [`ledger_ui`](https://pub.dev/packages/ledger_ui), added with `flutter pub add ledger_ui`. Setup, styles and palettes: [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ledger.md).

## Go up to a parent folder

```dart
import 'package:ledger_ui/ledger_ui.dart';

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
        LedgerBreadcrumb([
          LedgerCrumb(
            'Files',
            onTap: inDrafts ? () => setState(() => inDrafts = false) : null,
          ),
          if (inDrafts) const LedgerCrumb('Drafts'),
        ]),
        const SizedBox(height: 12),
        if (inDrafts)
          const Text('Drafts folder')
        else
          LedgerButton(
            Text('Open Drafts'),
            onPressed: () => setState(() => inDrafts = true),
          ),
      ],
    ),
  );
}

void main() => runApp(
  const LedgerApp(
    currency: 'USD',
    home: Center(child: VisitParent()),
  ),
);
```

## Parameters

- `crumbs`: Path from the outermost folder to the current location.

API: [LedgerBreadcrumb](https://pub.dev/documentation/ledger_ui/latest/ledger_ui/LedgerBreadcrumb-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to an ancestor and activate it. Once at Files, use Open Drafts to return.
- **Screen readers.** Read the path in order, then inspect which crumbs are links and which identify the current location.
- **Direction and type.** Compare the order and separators in RTL. At 200% text, try both the full trail and its shorter parent view.
