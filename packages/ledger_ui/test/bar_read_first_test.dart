// A screen reader reads the app bar before the page.
import 'package:flutter/widgets.dart';
import 'package:ledger_ui/ledger_ui.dart';
import 'package:ui_core_test/reading_order.dart';

void main() {
  testBarReadFirst(
    app: (home) =>
        LedgerApp(currency: 'USD', brightness: Brightness.light, home: home),
    page: (title, actions, body) => LedgerScreen(
      topBar: LedgerTopBar(title: Text(title), actions: actions),
      body: body,
    ),
  );
}
