# Breadcrumbs: `LedgerBreadcrumb`

Breadcrumbs show where a page lies and lead back to the levels above it.

**Use them** for a page several levels deep, such as a folder within folders.

**Use instead:**

- [`LedgerStepProgress`](step-progress.md) for the steps of a task.

## How it is made

`LedgerBreadcrumb(crumbs)`

- `List<LedgerCrumb> crumbs`: The pages, the current one last.

Has to be true: `crumbs.length > 0`.

## Its pieces

`LedgerCrumb(label, …)`: One page of a `LedgerBreadcrumb`.

- `String label`: Its name.
- `VoidCallback? onTap`: Opens the page; null for the current one.

Used with it: [`LedgerButton`](button.md).

## Go up to a parent folder

You are in Drafts. Choose Files to go up to that folder, then open Drafts again.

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
```
