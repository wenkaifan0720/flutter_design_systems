// Stand-ins for the Material widgets the tests ported from material_ui's
// text field tests build around the field: an app, a page, a surface and a
// theme that give RawTextField what MaterialApp, Scaffold, Material and
// ThemeData give a TextField (an overlay, focus, the editing shortcuts,
// Material's input text style, a target platform), with no Material.

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

/// What the tests set on ThemeData: Material 2. (A test's target platform
/// is its variant: RawTextField follows `defaultTargetPlatform` where a
/// TextField follows `Theme.of(context).platform`.)
class TestTheme {
  /// Makes the theme.
  const TestTheme({this.material2 = false});

  /// Whether the test asked for Material 2's text style.
  final bool material2;

  /// The style a TextField's text starts from: Material 3's bodyLarge, or
  /// Material 2's titleMedium (Typography.material2014's: no letter spacing).
  TextStyle get inputStyle => material2
      ? const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w400,
          textBaseline: TextBaseline.alphabetic,
          color: Color(0xDD000000),
        )
      : const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w400,
          letterSpacing: 0.5,
          height: 1.5,
          textBaseline: TextBaseline.alphabetic,
          leadingDistribution: TextLeadingDistribution.even,
          color: Color(0xFF1D1B20),
        );
}

class _TestThemeScope extends InheritedWidget {
  const _TestThemeScope({required this.theme, required super.child});

  final TestTheme theme;

  static TestTheme of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_TestThemeScope>()?.theme ??
      const TestTheme();

  @override
  bool updateShouldNotify(_TestThemeScope oldWidget) =>
      theme != oldWidget.theme;
}

/// Theme's stand-in: [data]'s text style for [child].
class TestThemed extends StatelessWidget {
  /// Makes the theme scope.
  const TestThemed({super.key, required this.data, required this.child});

  /// The theme.
  final TestTheme data;

  /// What the theme applies to.
  final Widget child;

  @override
  Widget build(BuildContext context) => _TestThemeScope(
    theme: data,
    child: DefaultTextStyle(style: data.inputStyle, child: child),
  );
}

/// MaterialApp's stand-in: a WidgetsApp with [home] and [theme]'s text
/// style.
class TestApp extends StatelessWidget {
  /// Makes the app.
  const TestApp({
    super.key,
    required this.home,
    this.theme,
    this.restorationScopeId,
  });

  /// The first page.
  final Widget home;

  /// The theme's text style.
  final TestTheme? theme;

  /// The app's restoration scope.
  final String? restorationScopeId;

  @override
  Widget build(BuildContext context) {
    final resolved = theme ?? const TestTheme();
    return _TestThemeScope(
      theme: resolved,
      child: WidgetsApp(
        color: const Color(0xFF6750A4),
        debugShowCheckedModeBanner: false,
        restorationScopeId: restorationScopeId,
        pageRouteBuilder: <T>(RouteSettings settings, WidgetBuilder builder) =>
            PageRouteBuilder<T>(
              settings: settings,
              // A page route's semantics, as MaterialPageRoute's.
              pageBuilder: (context, _, _) => Semantics(
                scopesRoute: true,
                explicitChildNodes: true,
                child: builder(context),
              ),
            ),
        home: home,
        builder: (context, child) =>
            DefaultTextStyle(style: resolved.inputStyle, child: child!),
      ),
    );
  }
}

/// Material's stand-in: the theme's input text style under [child].
class TestMaterial extends StatelessWidget {
  /// Makes the surface.
  const TestMaterial({super.key, required this.child});

  /// What the surface holds.
  final Widget child;

  @override
  Widget build(BuildContext context) => DefaultTextStyle(
    style: _TestThemeScope.of(context).inputStyle,
    child: child,
  );
}

/// Scaffold's stand-in: [body] at the top, as wide as the page, clear of
/// the keyboard.
class TestScaffold extends StatelessWidget {
  /// Makes the page.
  const TestScaffold({super.key, required this.body});

  /// The page's content.
  final Widget body;

  @override
  Widget build(BuildContext context) {
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    return TestMaterial(
      child: ScrollNotificationObserver(
        child: Padding(
          padding: EdgeInsets.only(bottom: keyboard),
          child: MediaQuery.removeViewInsets(
            context: context,
            removeBottom: true,
            child: LayoutBuilder(
              builder: (context, constraints) => Align(
                alignment: AlignmentDirectional.topStart,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minWidth: constraints.maxWidth,
                    maxWidth: constraints.maxWidth,
                    maxHeight: constraints.maxHeight,
                  ),
                  child: body,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A button's stand-in: [child], pressed by a tap.
class TestButton extends StatelessWidget {
  /// Makes the button.
  const TestButton({super.key, required this.onPressed, required this.child});

  /// Called on a tap.
  final VoidCallback? onPressed;

  /// What the button shows.
  final Widget child;

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: onPressed,
    child: SizedBox(width: 48, height: 48, child: child),
  );
}

/// The Material colours the tests name.
abstract final class TestColors {
  static const Color black = Color(0xFF000000);
  static const Color black38 = Color(0x61000000);
  static const Color black45 = Color(0x73000000);
  static const Color blue = Color(0xFF2196F3);
  static const Color deepPurpleAccent = Color(0xFF7C4DFF);
  static const Color green = Color(0xFF4CAF50);
  static const Color grey = Color(0xFF9E9E9E);
  static const Color orange = Color(0xFFFF9800);
  static const Color pink = Color(0xFFE91E63);
  static const Color purple = Color(0xFF9C27B0);
  static const Color red = Color(0xFFF44336);
  static const Color teal = Color(0xFF009688);
  static const Color transparent = Color(0x00000000);
}

/// The entries of the field's menu as ui_core's default menu draws them.
Finder findMenuButtons() => find.byWidgetPredicate(
  (widget) => '${widget.runtimeType}' == '_PlainEntry',
);

/// The frame Material's default InputDecoration gives a TextField, for the
/// tests whose geometry counts it: 8 (Material 3) or 12 (Material 2) above
/// and below the text, at least 48 high with the text centred, and the
/// counter below when the field has a maxLength.
Widget materialFrame(BuildContext context, RawTextFieldDetails field) =>
    _frame(context, field, expands: false);

/// [materialFrame] for a field that expands to its parent's height.
Widget materialFrameExpanding(
  BuildContext context,
  RawTextFieldDetails field,
) => _frame(context, field, expands: true);

Widget _frame(
  BuildContext context,
  RawTextFieldDetails field, {
  required bool expands,
}) {
  final material2 = _TestThemeScope.of(context).material2;
  Widget box = Padding(
    padding: EdgeInsets.symmetric(vertical: material2 ? 12 : 8),
    child: field.editableText,
  );
  if (!expands) {
    box = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        heightFactor: 1,
        child: box,
      ),
    );
  }
  final maxLength = field.maxLength;
  if (maxLength == null) return box;
  final counter = maxLength > 0
      ? '${field.currentLength}/$maxLength'
      : '${field.currentLength}';
  return Column(
    mainAxisSize: expands ? MainAxisSize.max : MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (expands) Expanded(child: box) else box,
      Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Align(
          alignment: AlignmentDirectional.centerEnd,
          child: Semantics(
            container: true,
            liveRegion: field.focused,
            child: Text(
              counter,
              style: const TextStyle(fontSize: 12),
              overflow: TextOverflow.ellipsis,
              semanticsLabel: field.semanticCounterText,
            ),
          ),
        ),
      ),
    ],
  );
}
