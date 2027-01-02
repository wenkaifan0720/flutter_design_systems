// The list "On this page", as every design system has it.
import 'package:ledger_ui/ledger_ui.dart';
import 'package:ui_core_test/contents.dart';

void main() => testContents(
  app: (home) => LedgerApp(currency: 'USD', home: home),
  contents: (page) => LedgerContents(child: page),
  heading: (title) => LedgerHead(Text(title)),
  pagePadding: 24,
);
