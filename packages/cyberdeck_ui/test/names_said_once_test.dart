// A screen reader hears a part's name once: the words it draws, in capitals
// here, are that name again.
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final (part, name, child) in [
    (
      'link',
      'Reading guide',
      CyberdeckLink(label: const Text('Reading guide'), onPressed: () {}),
    ),
    (
      'breadcrumb',
      'Files',
      CyberdeckBreadcrumb(
        items: [
          CyberdeckBreadcrumbItem(label: const Text('Files'), onPressed: () {}),
          const CyberdeckBreadcrumbItem(label: Text('Drafts')),
        ],
      ),
    ),
    (
      'avatar',
      'Ana Lee',
      const CyberdeckAvatar(initials: 'AL', semanticLabel: 'Ana Lee'),
    ),
    ('avatar of initials', 'AL', const CyberdeckAvatar(initials: 'al')),
    (
      'media without its picture',
      'Route guide cover',
      const SizedBox(
        width: 200,
        child: CyberdeckMedia(
          semanticLabel: 'Route guide cover',
          aspectRatio: 2,
        ),
      ),
    ),
  ]) {
    testWidgets('a $part says its name once', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(CyberdeckApp(home: Center(child: child)));
      await tester.pumpAndSettle();
      final said = [
        for (final node in tester.semantics.simulatedAccessibilityTraversal())
          node.getSemanticsData().label,
      ];
      expect(
        said.where((s) => s.toLowerCase() == name.toLowerCase()),
        hasLength(1),
        reason: '$said',
      );
      expect(said.where((s) => s.contains('\n')), isEmpty, reason: '$said');
      handle.dispose();
    });
  }
}
