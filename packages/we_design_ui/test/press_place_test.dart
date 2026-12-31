// Where something opens is asked while the widget with the focus leaves the app: it has no place any more.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:we_design_ui/src/parts/opening.dart';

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
          (context) => place = WePressPlace.of(context),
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
    expect(place, const Offset(400, 300));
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
