// A sample from the package's README or doc/recipes.md, compiled here;
// readme_samples_test.dart checks the docs show it as written.
import 'package:flutter/widgets.dart';

/// The column a form's fields stand in, each at the column's width.
class InkFormColumn extends StatelessWidget {
  const InkFormColumn({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.topStart,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 720),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: children,
      ),
    ),
  );
}
