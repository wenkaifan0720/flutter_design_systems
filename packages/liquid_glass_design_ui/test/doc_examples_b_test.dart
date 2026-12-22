import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

// The dartdoc examples of the bars, menus and dialogs, as code: each builds, so an example can't drift from the API it shows. Names an app would have (photos,
// mail, Box) are stand-ins here.
enum Box { inbox, sent, drafts }

Future<void> show(WidgetTester t, Widget home) async {
  await t.pumpWidget(
    WidgetsApp(
      color: const Color(0xFF0088FF),
      pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
        settings: settings,
        pageBuilder: (context, _, _) => builder(context),
      ),
      builder: (context, child) => GlassScope(child: child!),
      home: home,
    ),
  );
  await t.pumpAndSettle();
}

void main() {
  const icon = Icon(IconData(0xe000));
  final ran = <String>[];
  void run(String what) => ran.add(what);

  testWidgets('the alert, the confirmation dialog and their actions', (
    t,
  ) async {
    var asking = true;
    await show(
      t,
      StatefulBuilder(
        builder: (context, setState) => Center(
          child: GlassConfirmationDialog(
            open: asking,
            onOpenChanged: (open) => setState(() => asking = open),
            title: 'Delete this photo?',
            actions: [
              GlassAlertAction(
                label: 'Delete Photo',
                destructive: true,
                onPressed: () => run('delete'),
              ),
              GlassAlertAction(label: 'Cancel', cancel: true, onPressed: () {}),
            ],
            child: GlassButton(
              onPressed: () => setState(() => asking = true),
              child: icon,
            ),
          ),
        ),
      ),
    );
    expect(find.text('Delete Photo'), findsOneWidget);
    final alert = GlassAlert(
      title: 'Delete this photo?',
      message: 'It will be gone from all your devices.',
      actions: [
        GlassAlertAction(label: 'Cancel', cancel: true, onPressed: () {}),
        GlassAlertAction(
          label: 'Delete',
          destructive: true,
          onPressed: () => run('delete'),
        ),
      ],
    );
    expect(
      RawDialogRoute<void>(pageBuilder: (context, _, _) => alert),
      isNotNull,
    );
  });

  test("the menus' entries", () {
    final edit = [
      GlassEditMenuItem(
        label: 'Look Up',
        icon: icon,
        onPressed: () => run('look up'),
      ),
      GlassEditMenuItem.submenu(
        label: 'Format',
        items: [GlassEditMenuItem(label: 'Bold', onPressed: () => run('bold'))],
      ),
    ];
    final menu = [
      GlassMenuItem(label: 'Copy', icon: icon, onSelected: () => run('copy')),
      GlassMenuItem.submenu(
        label: 'Sort By',
        items: [
          GlassMenuItem(label: 'Date', onSelected: () {}),
          GlassMenuItem(label: 'Name', onSelected: () {}),
        ],
      ),
      const GlassMenuItem.divider(),
      GlassMenuItem(
        label: 'Delete',
        icon: icon,
        destructive: true,
        onSelected: () => run('delete'),
      ),
    ];
    expect((edit.length, menu.length), (2, 4));
  });

  test('swipe actions, sidebar places and column items', () {
    final swipe = GlassSwipeAction(
      label: 'Archive',
      icon: icon,
      color: const Color(0xFF8E8E93),
      onPressed: () => run('archive'),
    );
    const section = GlassSidebarSection(
      title: Text('Mailboxes'),
      items: [
        GlassSidebarItem(value: Box.inbox, icon: icon, label: Text('Inbox')),
        GlassSidebarItem(value: Box.sent, icon: icon, label: Text('Sent')),
      ],
    );
    const drafts = GlassSidebarItem(
      value: Box.drafts,
      icon: icon,
      label: Text('Drafts'),
    );
    const item = GlassColumnItem(
      value: 1,
      title: Text('Ana'),
      subtitle: Text('Lunch on Friday?'),
    );
    expect(
      (swipe.destructive, section.items.length, drafts.value, item.value),
      (false, 2, Box.drafts, 1),
    );
  });

  testWidgets('a refresh started from elsewhere', (t) async {
    final refresher = GlobalKey<GlassRefreshControlState>();
    var fetched = 0;
    await show(
      t,
      GlassRefreshControl(
        key: refresher,
        onRefresh: () async => fetched++,
        child: ListView(
          physics: const GlassBouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          children: const [SizedBox(height: 900)],
        ),
      ),
    );
    final done = refresher.currentState?.refresh();
    await t.pumpAndSettle();
    await done;
    expect(fetched, 1);
  });
}
