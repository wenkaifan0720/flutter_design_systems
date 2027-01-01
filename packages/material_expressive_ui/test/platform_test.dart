/// Platform-specific scrolling, text selection and back navigation in the
/// Material Expressive host.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_expressive_ui/material_expressive_ui.dart';
import 'package:ui_core/ui_core.dart';

// The look's app: its scroll behaviour is the platform's (a stretch on
// Android), as MaterialApp's is.
Widget _app(Widget home) => ExpressiveApp(home: home);

Widget _rows() => Column(
  children: <Widget>[
    for (var i = 0; i < 40; i++)
      SizedBox(height: ExpressiveSpacing.s48, child: Text('Row $i')),
  ],
);

/// Runs [body] with the platform overridden to [platform].
Future<void> _on(TargetPlatform platform, Future<void> Function() body) async {
  debugDefaultTargetPlatformOverride = platform;
  try {
    await body();
  } finally {
    debugDefaultTargetPlatformOverride = null;
  }
}

/// Whether [physics] or any physics it applies to is [T].
bool _has<T extends ScrollPhysics>(ScrollPhysics? physics) {
  for (var p = physics; p != null; p = p.parent) {
    if (p is T) return true;
  }
  return false;
}

void main() {
  for (final platform in <TargetPlatform>[
    TargetPlatform.android,
    TargetPlatform.iOS,
  ]) {
    final android = platform == TargetPlatform.android;

    testWidgets('${platform.name}: a screen overscrolls the platform\'s way '
        '(${android ? 'stretch' : 'rubber band'}), collapsing or not', (
      tester,
    ) async {
      await _on(platform, () async {
        for (final title in <String?>['Journal', null]) {
          await tester.pumpWidget(
            _app(
              ExpressiveScaffold(
                key: ValueKey<String?>(title),
                title: title == null ? null : Text(title),
                body: _rows(),
              ),
            ),
          );
          final scrollable = find.byType(Scrollable).first;
          final physics = tester
              .state<ScrollableState>(scrollable)
              .position
              .physics;
          expect(
            find.byType(StretchingOverscrollIndicator),
            android ? findsWidgets : findsNothing,
            reason: 'title: $title',
          );
          expect(find.byType(GlowingOverscrollIndicator), findsNothing);
          expect(
            _has<BouncingScrollPhysics>(physics),
            !android,
            reason: 'title: $title',
          );
          expect(
            _has<ClampingScrollPhysics>(physics),
            android,
            reason: 'title: $title',
          );
        }
      });
    });

    testWidgets('${platform.name}: a long press in a text field raises '
        "Expressive's selection handles and menu", (tester) async {
      await _on(platform, () async {
        final controller = TextEditingController(text: 'Morning pages');
        addTearDown(controller.dispose);
        await tester.pumpWidget(
          _app(
            ExpressiveScaffold(
              title: const Text('Entry'),
              body: ExpressiveTextField(
                controller: controller,
                labelText: 'Note',
              ),
            ),
          ),
        );
        final editable = find.byType(EditableText);
        await tester.longPress(editable);
        await tester.pumpAndSettle();
        // An iPhone's menu comes at a tap on the caret that the hold put there.
        if (platform == TargetPlatform.iOS) {
          await tester.pump(const Duration(seconds: 1));
          await tester.tap(editable);
          await tester.pumpAndSettle();
        }

        final state = tester.state<EditableTextState>(editable);
        expect(state.selectionOverlay?.toolbarIsVisible, isTrue);
        expect(state.selectionOverlay?.handlesAreVisible, isTrue);
        final controls = tester
            .widget<EditableText>(editable)
            .selectionControls;
        expect(controls, ExpressiveTextSelectionControls.of(platform));
        expect(find.byType(ExpressiveTextContextMenu), findsOneWidget);
        // A phone's menu: one line that pages.
        expect(find.byType(RawTextSelectionMenuBar), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    });

    testWidgets('${platform.name}: the back glyph is Material\'s arrow', (
      tester,
    ) async {
      await _on(platform, () async {
        await tester.pumpWidget(
          _app(const ExpressiveScaffold(body: SizedBox())),
        );
        tester
            .state<NavigatorState>(find.byType(Navigator))
            .push(
              PageRouteBuilder<void>(
                pageBuilder: (context, _, _) => const ExpressiveScaffold(
                  title: Text('Entry'),
                  body: SizedBox(),
                ),
              ),
            );
        await tester.pumpAndSettle();
        expect(find.byIcon(ExpressiveSymbols.arrowBack), findsOneWidget);
      });
    });
  }
}
