import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polariscope_ui/polariscope_ui.dart';

import 'support.dart';

void main() {
  testWidgets('badges, tags and a banner read and act', (tester) async {
    var gone = 0;
    var closed = 0;
    await tester.pumpWidget(
      host(
        SizedBox(
          width: 360,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const PolariscopeBadge(
                label: '3',
                semanticLabel: '3 unread',
                child: PolariscopeIcon(PolariscopeIcons.bell),
              ),
              const PolariscopeBadge(),
              PolariscopeTag(
                label: 'Due today',
                tone: PolariscopeTone.warning,
                onDeleted: () => gone++,
              ),
              PolariscopeBanner(
                tone: PolariscopeTone.warning,
                title: const Text('Offline'),
                message: const Text('Changes save when you reconnect.'),
                onDismiss: () => closed++,
              ),
            ],
          ),
        ),
      ),
    );
    expect(find.bySemanticsLabel('3 unread'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Delete Due today'));
    expect(gone, 1);
    await tester.tap(find.bySemanticsLabel('Close'));
    expect(closed, 1);
  });

  testWidgets('a status view, skeletons and a meter lay out', (tester) async {
    await tester.pumpWidget(
      host(
        SizedBox(
          width: 360,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              PolariscopeStatusView(
                icon: const PolariscopeIcon(PolariscopeIcons.list),
                title: const Text('No tasks yet'),
                message: const Text('Tasks you add show here.'),
                actions: [
                  PolariscopeButton.primary(
                    onPressed: () {},
                    child: const Text('Add a task'),
                  ),
                ],
              ),
              const PolariscopeSkeleton.circle(),
              const PolariscopeSkeleton(width: 200),
              const PolariscopeMeter(
                value: 0.9,
                high: 0.8,
                semanticLabel: 'Storage',
              ),
            ],
          ),
        ),
        textScale: 2,
      ),
    );
    expect(tester.takeException(), isNull);
    expect(find.text('No tasks yet'), findsOneWidget);
    expect(
      tester.getSemantics(find.bySemanticsLabel('Storage')),
      isSemantics(value: '90%'),
    );
  });

  testWidgets('a spinner turns, and stands still with Reduce Motion', (
    tester,
  ) async {
    await tester.pumpWidget(host(const PolariscopeSpinner()));
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.hasRunningAnimations, isTrue);
    await tester.pumpWidget(host(const PolariscopeSpinner(), reduce: true));
    await tester.pump();
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('pull to refresh runs the refresh', (tester) async {
    var refreshed = 0;
    await tester.pumpWidget(
      host(
        SizedBox(
          width: 360,
          height: 500,
          child: PolariscopeRefreshIndicator(
            onRefresh: () async => refreshed++,
            child: ListView(
              children: [
                for (var i = 0; i < 20; i++)
                  SizedBox(height: 48, child: Text('Row $i')),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.fling(find.text('Row 0'), const Offset(0, 300), 1000);
    await tester.pumpAndSettle();
    expect(refreshed, 1);
  });

  testWidgets('a selection in a text field shows Polariscope\'s menu', (
    tester,
  ) async {
    final text = TextEditingController(text: 'Quiet hours');
    addTearDown(text.dispose);
    await tester.pumpWidget(
      host(
        SizedBox(
          width: 320,
          child: PolariscopeTextField(controller: text, label: 'Title'),
        ),
      ),
    );
    await tester.longPress(find.byType(EditableText));
    await tester.pumpAndSettle();
    expect(find.byType(PolariscopeTextSelectionMenu), findsOneWidget);
    expect(find.byType(PolariscopeMenuItem), findsWidgets);
  });

  testWidgets('a toolbar and a floating key press', (tester) async {
    var pressed = 0;
    await tester.pumpWidget(
      host(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            PolariscopeToolbar(
              semanticLabel: 'Formatting',
              children: [
                PolariscopeIconButton(
                  flat: true,
                  icon: const PolariscopeIcon(PolariscopeIcons.edit),
                  semanticLabel: 'Edit',
                  onPressed: () => pressed++,
                ),
                const PolariscopeToolbarDivider(),
                PolariscopeIconButton(
                  flat: true,
                  icon: const PolariscopeIcon(PolariscopeIcons.trash),
                  semanticLabel: 'Delete',
                  onPressed: () {},
                ),
              ],
            ),
            PolariscopeFloatingActionButton(
              icon: const PolariscopeIcon(PolariscopeIcons.plus),
              label: const Text('New task'),
              onPressed: () => pressed++,
            ),
          ],
        ),
      ),
    );
    await tester.tap(find.bySemanticsLabel('Edit'));
    await tester.tap(find.text('New task'));
    await tester.pumpAndSettle();
    expect(pressed, 2);
  });
}
