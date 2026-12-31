// Where something opens is asked while the widget with the focus leaves the app, and once an app is gone: neither has a
// place any more.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:one_design_ui/src/parts/common.dart';

void main() {
  testWidgets('a widget that leaves with the focus has no place', (
    tester,
  ) async {
    FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.alwaysTraditional;
    addTearDown(
      () => FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.automatic,
    );
    Object? place = 'not asked';
    Widget page(Widget? child) => MediaQuery(
      data: const MediaQueryData(size: Size(800, 600)),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Center(child: child),
      ),
    );
    await tester.pumpWidget(
      page(
        _AsWeLeave(
          (context) => place = OnePressedPlace.now,
          child: const Focus(
            autofocus: true,
            child: SizedBox.square(dimension: 40),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pumpWidget(page(null));
    expect(tester.takeException(), isNull);
    expect(place, isNull);
  });

  testWidgets('an app that is gone has no pressed place', (tester) async {
    Widget app(Widget home) => WidgetsApp(
      key: UniqueKey(),
      color: const Color(0xFF000000),
      pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
        settings: settings,
        pageBuilder: (context, _, _) => builder(context),
      ),
      home: Center(child: home),
    );
    final button = find.byType(OnePressable);
    await tester.pumpWidget(
      app(
        const OnePressable(
          child: ColoredBox(
            color: Color(0xFF000000),
            child: SizedBox.square(dimension: 60),
          ),
        ),
      ),
    );
    await tester.tap(button);
    expect(OnePressedPlace.now, tester.getRect(button));
    await tester.pumpWidget(app(const SizedBox()));
    expect(OnePressedPlace.now, isNull);
  });
}

class _AsWeLeave extends StatefulWidget {
  const _AsWeLeave(this.ask, {required this.child});

  final void Function(BuildContext context) ask;
  final Widget child;

  @override
  State<_AsWeLeave> createState() => _AsWeLeaveState();
}

class _AsWeLeaveState extends State<_AsWeLeave> {
  @override
  void deactivate() {
    widget.ask(context);
    super.deactivate();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
