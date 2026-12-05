# ui_core example

A small app built on ui_core alone, with no Material and no Cupertino. Every pixel is the example's own; ui_core gives
it focus, the keyboard, the states, the springs and what a screen reader hears.

- [`lib/main.dart`](lib/main.dart): a report form, with a segmented choice, a labelled field and its error, a Save
  button, toasts, a menu at the pointer and a tooltip.
- [`lib/routes.dart`](lib/routes.dart): an alert, a bottom sheet, tabs, swipe rows, and a mail app in an adaptive
  shell (a bar, a rail or a sidebar by the window's width).
- [`lib/values.dart`](lib/values.dart): a date wheel, date, time and number fields, a rating, and charts with their
  data as a table.
- [`lib/ink_proof.dart`](lib/ink_proof.dart): a print proof, with a paper selector, a wheel of printed tints and a
  halftone strip.

The app is a bare `WidgetsApp` whose navigator stands in a `RawToaster`, so any page can show a toast:

```dart
class ExampleApp extends StatelessWidget {
  const ExampleApp({super.key});

  @override
  Widget build(BuildContext context) => WidgetsApp(
    color: _accent,
    title: 'ui_core example',
    pageRouteBuilder: <T>(RouteSettings settings, WidgetBuilder builder) =>
        PageRouteBuilder<T>(
          settings: settings,
          pageBuilder: (context, _, _) => builder(context),
        ),
    builder: (context, navigator) => DefaultTextStyle(
      style: const TextStyle(fontSize: 16, color: _ink),
      child: RawToaster(
        toastBuilder: (context, details) => _Toast(details: details),
        child: navigator!,
      ),
    ),
    home: const ReportPage(),
  );
}
```

Run it with `flutter run` in this folder. `flutter test` runs the tests that check each page: keyboard, focus,
semantics and tap targets.
