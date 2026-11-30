// Every example in the package's docs, compiled here (an example that stops
// compiling fails analysis) and run (testDocExamples, ui_core's template in
// doc_examples.dart). An example added to lib fails the first test until it
// is written out here; the names the examples assume are in
// doc_example_stubs.dart, or made first in their entry. A call that shows a
// route waits a frame; loading a font and an app's main are compiled, not
// run.
// ignore_for_file: prefer_const_constructors, prefer_const_literals_to_create_immutables, prefer_const_declarations, unnecessary_lambdas, avoid_redundant_argument_values, unused_local_variable, unused_element, unnecessary_import, unawaited_futures, discarded_futures, inference_failure_on_instance_creation, inference_failure_on_untyped_parameter, inference_failure_on_function_invocation
// The parts library's example is this file's own imports:
// lib/ui/my_card.dart, copied from package:frosted_ui/src/frosted/... and renamed.
import 'package:frosted_ui/frosted_parts.dart';
import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart' show FontLoader, LogicalKeyboardKey;
import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_host.dart';
import 'package:frosted_ui/frosted_ui.dart';

import 'doc_example_stubs.dart';
import 'doc_examples.dart';

void main() {
  tearDown(disposeOwned);
  testDocExamples(
    self: 'test/doc_examples_test.dart',
    wrap: (child) => MaterialApp(
      debugShowCheckedModeBanner: false,
      builder: (context, child) =>
          FrostedHost(brightness: Brightness.light, child: child!),
      home: Material(child: child),
    ),
    size: const Size(480, 600),
    examples: {
      'FrostedButton': (context) => FrostedButton(
        'Save',
        onPressed: save,
        style: FrostedStyle(
          fill: WidgetStatePropertyAll(Color(0xFF1F6FEB)),
          shape: WidgetStatePropertyAll(StadiumBorder()),
        ),
      ),
      'FrostedThemeData.opal': (context) {
        final theme = FrostedThemeData.opal().copyWith(
          components: const FrostedComponentThemes(
            card: FrostedStyle(
              padding: WidgetStatePropertyAll(EdgeInsets.all(24)),
            ),
          ),
        );
        return null;
      },
      'FrostedThemeData.shapeScheme': (context) {
        final theme = FrostedThemeData.opal().copyWith(
          shapeScheme: FrostedThemeData.defaultShapeScheme.copyWith(
            corners: FrostedThemeData.defaultShapeScheme.corners.scaled(1.25),
          ),
        );
        return null;
      },
      'FrostedThemeData.corner': (context) {
        final corner = context.frostedTheme.corner(RawCorner.medium, 14);
        return null;
      },
      'FrostedHost.density': (context) => MaterialApp(
        builder: (context, child) =>
            FrostedHost(density: FrostedDensity.compact, child: child!),
        home: const Text('Home'),
      ),
      'FrostedAccount': (context) => FrostedAccount(
        name: 'Maren Holt',
        initials: 'MH',
        meta: 'Profile and settings',
        unread: 1,
        onProfile: (context) => Navigator.of(context).pushNamed('/profile'),
      ),
      'FrostedAccountScope': (context) =>
          FrostedAccountScope(account: account, child: child),
      'FrostedAccountMarks': (context) => FrostedAccountMarks(
        account: const FrostedAccount(name: 'Maya Chen', initials: 'MC'),
      ),
      'FrostedBell': (context) => FrostedBell(
        unread: 1,
        onPressed: () => Navigator.of(context).pushNamed('/notifications'),
      ),
      'FrostedActionBar': (context) => FrostedActionBar(
        summary: '\$500.00',
        detail: 'To Maren Holt · arrives Thursday',
        label: 'Transfer',
        onPressed: transfer,
      ),
      'FrostedButtonGroup': (context) => FrostedButtonGroup(
        items: [
          FrostedButtonGroupItem(
            label: 'Undo',
            icon: Icon(FrostedGlyphs.back),
            showLabel: false,
            onPressed: undo,
          ),
          FrostedButtonGroupItem(
            label: 'Redo',
            icon: Icon(FrostedGlyphs.forward),
            showLabel: false,
            onPressed: redo,
          ),
        ],
      ),
      'FrostedKbd': (context) => FrostedKbd('Esc'),
      'FrostedKbd.combo': (context) =>
          FrostedKbd.combo(['⌘', 'K'], semanticsLabel: 'Command K'),
      'FrostedAvatar': (context) => FrostedAvatar(
        'MH',
        name: 'Profile and settings',
        onPressed: () => Navigator.of(context).pushNamed('/profile'),
      ),
      'FrostedAvatar 2': (context) => FrostedAvatar(
        'MS',
        style: const FrostedStyle(
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(10)),
            ),
          ),
        ),
      ),
      'FrostedProfileHero': (context) => FrostedProfileHero(
        initials: 'MH',
        name: 'Maren Holt',
        meta: 'Member since October 2023',
        contact: const ['maren.holt@example.com', '+1 (415) 555-0142'],
        counts: const [
          FrostedProfileCount(5, 'Accounts'),
          FrostedProfileCount(2, 'Cards'),
          FrostedProfileCount(3, 'Goals'),
        ],
      ),
      'FrostedAvatarGroup': (context) => FrostedAvatarGroup(const [
        'Maren Holt',
        'Jonas Reyes',
        'Ines Park',
      ], total: 7),
      'FrostedButton 2': (context) =>
          FrostedButton('Review transfer', expand: true, onPressed: review),
      'FrostedButton.destructive': (context) => FrostedButton.destructive(
        'Delete task',
        icon: Icon(FrostedGlyphs.delete),
        onPressed: delete,
      ),
      'FrostedButton.glass': (context) => FrostedButton.glass(
        'Clear filters',
        icon: Icon(FrostedGlyphs.close),
        onPressed: clear,
      ),
      'FrostedButton.glass 2': (context) => FrostedButton.glass(
        'See all',
        size: FrostedButtonSize.small,
        onPressed: seeAll,
      ),
      'FrostedButton.glass 3': (context) => FrostedButton.glass(
        'Save',
        onPressed: save,
        style: FrostedStyle(
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        ),
      ),
      'FrostedButtonRow': (context) => FrostedButtonRow(
        children: [
          FrostedButton.glass('Cancel', onPressed: cancel),
          FrostedButton(
            'Freeze',
            icon: Icon(FrostedGlyphs.snowflake),
            onPressed: freeze,
          ),
        ],
      ),
      'FrostedButtonRow 2': (context) => FrostedButtonRow(
        columns: 2,
        children: [FrostedButton.glass('Report a problem', onPressed: report)],
      ),
      'FrostedLink': (context) => FrostedLink(
        'at Blue Fern Café in October, \$6.48 a visit',
        link: 'Blue Fern Café',
        onPressed: openCategory,
      ),
      'FrostedLink 2': (context) => FrostedLink(
        'Change these any time in Profile.',
        link: 'Profile',
        onPressed: openProfile,
      ),
      'FrostedCalendar': (context) => FrostedCalendar(
        firstDate: DateTime(2026),
        lastDate: DateTime(2027, 12, 31),
        value: due,
        onChanged: (d) => setState(() => due = d),
      ),
      'FrostedDateRangePicker': (context) => FrostedDateRangePicker(
        firstDate: DateTime(2026),
        lastDate: DateTime(2027, 12, 31),
        value: trip,
        onChanged: (r) => setState(() => trip = r),
      ),
      'FrostedPane': (context) => FrostedPane(
        name: 'Groceries',
        hue: t.hues.orchid,
        spent: 412.36,
        budget: 450,
        variant: FrostedPaneVariant.featured,
        meta: '8% less than Sep',
        onPressed: open,
      ),
      'FrostedLineChart': (context) => FrostedLineChart(
        label: 'Visitors',
        labels: const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'],
        series: const [
          FrostedChartSeries('This week', [120, 180, 150, 210, 240]),
        ],
      ),
      'FrostedAreaChart': (context) => FrostedAreaChart(
        label: 'Storage used',
        labels: months,
        series: const [
          FrostedChartSeries('Photos', [2, 3, 3.5, 5, 6.2]),
        ],
        format: (v) => '${v.toStringAsFixed(1)} GB',
      ),
      'FrostedBarChart': (context) => FrostedBarChart(
        label: 'Steps',
        labels: const ['M', 'T', 'W', 'T', 'F'],
        current: 4,
        series: const [
          FrostedChartSeries('Steps', [6200, 8400, 7100, 9900, 4300]),
        ],
      ),
      'FrostedPieChart': (context) => FrostedPieChart(
        label: 'Time spent',
        center: Text('38 h'),
        slices: const [
          FrostedPieSlice('Focus', 18),
          FrostedPieSlice('Meetings', 12),
          FrostedPieSlice('Email', 8),
        ],
      ),
      'FrostedSparkline': (context) => FrostedSparkline(const [
        3,
        5,
        4,
        7,
        6,
        9,
      ], label: 'Sign-ups this week'),
      'FrostedRadioGroup': (context) => FrostedRadioGroup<String>(
        labelText: 'Plan',
        value: plan,
        onChanged: setPlan,
        options: const [
          FrostedRadio('free', 'Free'),
          FrostedRadio('pro', 'Pro', note: 'Billed yearly'),
        ],
      ),
      'FrostedRadio': (context) => FrostedRadioGroup<String>(
        labelText: 'Pay with',
        value: 'card',
        options: [
          FrostedRadio(
            'card',
            'Card',
            style: const FrostedStyle(
              edge: WidgetStatePropertyAll(Color(0xFF5B5BD6)),
            ),
          ),
        ],
      ),
      'FrostedRadioGroup 2': (context) => FrostedRadioGroup<String>(
        labelText: 'Delivery',
        value: speed,
        onChanged: (v) => setState(() => speed = v),
        options: const [
          FrostedRadio('standard', 'Standard', note: '3 to 5 days'),
          FrostedRadio('express', 'Express', note: 'Tomorrow'),
        ],
      ),
      'FrostedChip': (context) => FrostedChip(
        'Vegetarian',
        selected: veg,
        onPressed: () => setState(() => veg = !veg),
      ),
      'FrostedChip 2': (context) => FrostedChip(
        'ines@park.studio',
        icon: Icon(FrostedGlyphs.email),
        onDeleted: () => remove(email),
      ),
      'FrostedChip 3': (context) => FrostedChip(
        'Vegetarian',
        selected: veg,
        onPressed: toggle,
        style: const FrostedStyle(
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(8)),
            ),
          ),
        ),
      ),
      'FrostedRating': (context) => FrostedRating(
        value: stars,
        semanticLabel: 'Your rating',
        onChanged: (v) => setState(() => stars = v),
      ),
      'FrostedRating 2': (context) => FrostedRating(
        value: 4.5,
        semanticLabel: 'Average',
        allowHalf: true,
        size: 16,
      ),
      'FrostedFileUpload': (context) => FrostedFileUpload(
        labelText: 'Attachments',
        hintText: 'PDF or images, up to 10 MB',
        onPressed: pick,
        files: files,
        onRemoved: (f) => setState(() => files.remove(f)),
      ),
      'FrostedCheckRow': (context) => FrostedCheckRow(
        label: 'Email me a receipt',
        note: 'Sent to the address on file',
        value: receipt,
        onChanged: (v) => setState(() => receipt = v ?? false),
      ),
      'FrostedChoices': (context) => FrostedChoices<String>(
        semanticLabel: 'Size',
        options: const [
          FrostedSelectOption('s', 'Small'),
          FrostedSelectOption('m', 'Medium'),
          FrostedSelectOption('l', 'Large'),
        ],
        value: size,
        onChanged: (v) => setState(() => size = v),
      ),
      'FrostedColorPicker': (context) => FrostedColorPicker(
        value: tint,
        onChanged: (c) => setState(() => tint = c),
      ),
      'FrostedCombobox': (context) => FrostedCombobox<String>(
        labelText: 'Country',
        options: countries,
        value: country,
        onSelected: (v) => setState(() => country = v),
      ),
      'FrostedMultiSelect': (context) => FrostedMultiSelect<String>(
        labelText: 'Tags',
        options: tags,
        values: chosen,
        onChanged: (v) => setState(() => chosen = v),
      ),
      'FrostedMenuBar': (context) => FrostedMenuBar(
        menus: [
          RawMenuEntry(
            label: 'File',
            children: [
              RawMenuEntry(label: 'New', shortcut: '⌘N', onPressed: create),
              RawMenuEntry.divider(),
              RawMenuEntry(label: 'Close', onPressed: close),
            ],
          ),
        ],
      ),
      'FrostedContextMenu': (context) => FrostedContextMenu(
        items: [
          RawMenuEntry(label: 'Copy', onPressed: copy),
          RawMenuEntry.divider(),
          RawMenuEntry(label: 'Delete', onPressed: delete),
        ],
        child: card,
      ),
      'frostedShortcutLabel': (context) => RawMenuEntry(
        label: 'Redo',
        shortcut: frostedShortcutLabel(
          context,
          const SingleActivator(
            LogicalKeyboardKey.keyZ,
            meta: true,
            shift: true,
          ),
        ),
        onPressed: redo,
      ),
      'FrostedCommand.show': (context) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          FrostedCommand.show(
            context,
            commands: [
              RawCommand(
                label: 'New payment',
                group: 'Money',
                shortcut: '⌘P',
                onPressed: pay,
              ),
              RawCommand(label: 'Settings', onPressed: openSettings),
            ],
          );
        });
        return null;
      },
      'FrostedComposer': (context) => FrostedComposer(
        hintText: 'Message Maren',
        onSend: send,
        onAttach: attach,
      ),
      'FrostedFilterChipGroup': (context) => FrostedFilterChipGroup(
        options: const [
          FrostedFilterOption('all', 'All'),
          FrostedFilterOption('in', 'Money in'),
          FrostedFilterOption('out', 'Money out'),
        ],
        value: scope,
        onChanged: (v) => setState(() => scope = v),
      ),
      'FrostedSegmentedButton': (context) => FrostedSegmentedButton(
        segments: const [
          FrostedButtonSegment('1m', '1M'),
          FrostedButtonSegment('3m', '3M'),
          FrostedButtonSegment('1y', '1Y'),
          FrostedButtonSegment('all', 'All'),
        ],
        value: range,
        onChanged: (v) => setState(() => range = v),
        label: 'Range',
      ),
      'FrostedSegmentedButton 2': (context) => FrostedSegmentedButton(
        segments: segments,
        value: range,
        onChanged: setRange,
        label: 'Range',
        style: const FrostedStyle(
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(8)),
            ),
          ),
        ),
      ),
      'FrostedSwitch': (context) => FrostedSwitch(
        value: faceId,
        onChanged: (v) => setState(() => faceId = v),
        semanticLabel: 'Face ID',
      ),
      'FrostedSwitch 2': (context) => FrostedSwitch(
        value: on,
        onChanged: setOn,
        semanticLabel: 'Face ID',
        style: FrostedStyle(
          fill: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? const Color(0xFF2F7D5B)
                : null,
          ),
        ),
      ),
      'FrostedQuickActions': (context) => FrostedQuickActions([
        FrostedQuickAction(
          Icon(FrostedGlyphs.arrowLeftRight),
          'Transfer',
          onPressed: transfer,
        ),
        FrostedQuickAction(
          Icon(FrostedGlyphs.receipt),
          'Pay a bill',
          onPressed: bills,
        ),
        FrostedQuickAction(
          Icon(FrostedGlyphs.piggyBank),
          'Add to goal',
          onPressed: goal,
        ),
        FrostedQuickAction(
          Icon(FrostedGlyphs.split),
          'Split',
          onPressed: split,
        ),
      ]),
      'FrostedIconPicker': (context) => FrostedIconPicker(
        icons: const [
          FrostedIconChoice(FrostedGlyphs.plane, 'Plane'),
          FrostedIconChoice(FrostedGlyphs.bike, 'Bike'),
          FrostedIconChoice(FrostedGlyphs.house, 'Home'),
        ],
        value: icon,
        onChanged: (v) => setState(() => icon = v),
      ),
      'FrostedDataTable': (context) =>
          FrostedDataTable<({String payee, int cents})>(
            controller: RawDataTableController(
              rows: payments,
              pageSize: 10,
              columns: [
                RawDataColumn(
                  id: 'who',
                  label: 'Payee',
                  sortKey: (p) => p.payee,
                ),
                RawDataColumn(
                  id: 'sum',
                  label: 'Amount',
                  numeric: true,
                  sortKey: (p) => p.cents,
                ),
              ],
            ),
            cellBuilder: (context, p, column) =>
                Text(column.id == 'who' ? p.payee : money(p.cents)),
          ),
      'FrostedTreeView': (context) => FrostedTreeView<String>(
        controller: RawTreeController(
          roots: const ['Bills', 'Trips'],
          childrenOf: (f) => folders[f] ?? const <String>[],
        ),
        labelOf: (f) => f,
        onActivate: open,
      ),
      'FrostedDialog': (context) => FrostedDialog(
        title: 'Freeze this card?',
        message: 'Payments stop until you unfreeze it.',
        confirmLabel: 'Freeze',
        cancelLabel: 'Cancel',
        onConfirm: freeze,
        onCancel: close,
      ),
      'FrostedDialog 2': (context) => FrostedDialog(
        title: 'Leave the group?',
        style: const FrostedStyle(
          padding: WidgetStatePropertyAll(EdgeInsets.all(32)),
        ),
      ),
      'FrostedPasswordField': (context) => FrostedPasswordField(
        labelText: 'Password',
        value: password,
        onChanged: (v) => setState(() => password = v),
      ),
      'FrostedInputGroup': (context) => FrostedInputGroup(
        labelText: 'Website',
        prefix: Text('https://'),
        suffix: Text('.com'),
        value: site,
        onChanged: (v) => setState(() => site = v),
      ),
      'FrostedInputOtp': (context) => FrostedInputOtp(
        labelText: 'Code from your text',
        onCompleted: verify,
      ),
      'FrostedFormField': (context) => FrostedFormField(
        labelText: 'Notify me',
        helperText: 'Pick at least one',
        child: Row(children: [chipA, chipB]),
      ),
      'FrostedTextField': (context) => FrostedTextField(
        labelText: 'Name',
        hintText: 'What are you saving for?',
        value: name,
        onChanged: (v) => setState(() => name = v),
      ),
      'FrostedTextField 2': (context) => FrostedTextField(
        labelText: 'Name',
        value: name,
        onChanged: setName,
        style: FrostedStyle(
          edge: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.focused)
                ? const Color(0xFF5B5BD6)
                : null,
          ),
        ),
      ),
      'FrostedTextFormField': (context) {
        String? title;
        return FrostedTextFormField(
          labelText: 'Title',
          validator: (v) =>
              (v ?? '').trim().isEmpty ? 'Give the book a title' : null,
          onSaved: (v) => title = v!,
        );
      },
      'FrostedDateField': (context) {
        DateTime? finished;
        return FrostedDateField(
          labelText: 'Finished',
          value: finished,
          lastDate: DateTime.now(),
          onChanged: (day) => setState(() => finished = day),
        );
      },
      'FrostedAppShell': (context) => FrostedAppShell(
        header: const FrostedWordmark('Harbor'),
        destinations: const [
          FrostedNavItem(Icon(FrostedGlyphs.house), 'Home'),
          FrostedNavItem(Icon(FrostedGlyphs.person), 'Account'),
        ],
        branches: [
          (context) => const Text('Home'),
          (context) => const Text('Account'),
        ],
      ),
      'FrostedHost 2': (context) => MaterialApp(
        builder: (context, child) => FrostedHost(
          theme: FrostedThemeData.from(accent: const Color(0xFF0A7CFF)),
          child: child!,
        ),
        home: const Text('Home'),
      ),
      'FrostedApp': (context) {
        void main() => runApp(
          const FrostedApp(
            home: FrostedScaffold(
              topBar: FrostedAppBar(title: 'Books'),
              body: FrostedListTile(title: 'Middlemarch'),
            ),
          ),
        );

        return main;
      },
      'FrostedPageRoute': (context) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          Navigator.of(context).push(
            FrostedPageRoute<void>(builder: (context) => const AccountPage()),
          );
        });
        return null;
      },
      'FrostedTextArea': (context) => FrostedTextArea(
        labelText: 'Notes',
        hintText: 'Anything the team should know',
        value: notes,
        onChanged: (v) => setState(() => notes = v),
      ),
      'FrostedAmountField': (context) => FrostedAmountField(
        labelText: 'Amount',
        value: amount,
        onChanged: (v) => setState(() => amount = v),
      ),
      'FrostedSearchField': (context) => FrostedSearchField(
        hintText: 'Search activity',
        value: query,
        onChanged: (v) => setState(() => query = v),
      ),
      'FrostedSearchLink': (context) => FrostedSearchLink(
        hintText: 'Search activity',
        onPressed: () => Navigator.of(context).pushNamed('/activity/search'),
      ),
      'FrostedPickerRow': (context) => FrostedPickerRow(
        label: 'From',
        title: 'Everyday',
        subtitle: 'Checking ·· 4821',
        leading: FrostedIconMark(Icon(FrostedGlyphs.wallet), hue: t.hues.cyan),
        trailing: const FrostedAmount(6248.30, signed: false),
        onPressed: pickFrom,
      ),
      'FrostedNumberField': (context) => FrostedNumberField(
        value: guests,
        onChanged: (v) => setState(() => guests = v),
        labelText: 'Guests',
        min: 1,
        max: 12,
        step: 1,
        unit: (n) => n == 1 ? 'person' : 'people',
      ),
      'FrostedSelect': (context) => FrostedSelect<String>(
        labelText: 'Room',
        options: const [
          FrostedSelectOption('k', 'Kitchen'),
          FrostedSelectOption('s', 'Study'),
        ],
        value: room,
        onChanged: (v) => setState(() => room = v),
      ),
      'FrostedSwitchRow': (context) => FrostedSwitchRow(
        label: 'Face ID',
        note: 'To open the app and approve payments',
        value: faceId,
        onChanged: (v) => setState(() => faceId = v),
      ),
      'FrostedValueRow': (context) => FrostedValueRow(
        title: 'Monthly spending limit',
        subtitle: r'$1,259.82 spent in October',
        value: r'$2,000',
        onPressed: openLimit,
      ),
      'FrostedSettingsGroup': (context) => FrostedSettingsGroup(
        title: 'Security',
        children: [
          FrostedSwitchRow(
            label: 'Face ID',
            note: 'To open the app and approve payments',
            value: faceId,
            onChanged: setFaceId,
          ),
          FrostedValueRow(title: 'Change passcode', onPressed: openPasscode),
        ],
      ),
      'FrostedFormRow': (context) => FrostedFormRow(
        label: 'Currency',
        value: 'USD',
        onPressed: pickCurrency,
      ),
      'FrostedFieldPair': (context) => FrostedFieldPair(
        FrostedAmountField(
          labelText: 'Target',
          size: FrostedAmountFieldSize.small,
          value: target,
          onChanged: setTarget,
        ),
        FrostedTextField(
          labelText: 'Date',
          hintText: 'Month and year',
          value: date,
          onChanged: setDate,
        ),
      ),
      'FrostedFormSection': (context) {
        const name = Text('Name');
        const target = Text('Target');
        const date = Text('Date');
        return FrostedFormSection(
          title: 'New goal',
          children: [name, FrostedFieldPair(target, date), icons],
        );
      },
      'FrostedSurface': (context) => FrostedSurface(
        material: FrostedMaterial.sheer,
        borderRadius: BorderRadius.circular(20),
        padding: const EdgeInsets.all(16),
        child: Text('Balance'),
      ),
      'Positioned.fill': (context) =>
          Stack(children: [Positioned.fill(child: FrostedBackdropView())]),
      'FrostedDivider': (context) => FrostedDivider(),
      'FrostedDivider 2': (context) => FrostedDivider(height: 24, indent: 16),
      'FrostedDivider.vertical': (context) =>
          FrostedDivider.vertical(width: 16),
      'FrostedBadge': (context) =>
          FrostedBadge(3, child: Icon(FrostedGlyphs.notifications)),
      'FrostedBadge.dot': (context) => FrostedBadge.dot(
        label: 'New',
        child: FrostedAvatar('IP', name: 'Ines Park'),
      ),
      'FrostedBadge 2': (context) => FrostedBadge(12),
      'FrostedBadge 3': (context) => FrostedBadge(
        3,
        style: const FrostedStyle(
          fill: WidgetStatePropertyAll(Color(0xFF5B5BD6)),
        ),
        child: inboxIcon,
      ),
      'FrostedDisclosure': (context) => FrostedDisclosure(
        title: 'What does the plan include?',
        child: Text(answer),
      ),
      'FrostedDisclosure 2': (context) {
        var open = false;
        return FrostedDisclosure(
          title: 'Advanced',
          meta: '3 settings',
          expanded: open,
          onExpansionChanged: (v) => setState(() => open = v),
          child: settings,
        );
      },
      'FrostedTimeline': (context) => FrostedTimeline(
        entries: const [
          FrostedTimelineEntry(title: 'Order placed', time: '9:02'),
          FrostedTimelineEntry(title: 'Packed', time: '11:40', current: true),
          FrostedTimelineEntry(title: 'Out for delivery'),
        ],
      ),
      'FrostedTable': (context) => FrostedTable(
        columns: const [
          FrostedTableColumn('Item'),
          FrostedTableColumn('Qty', numeric: true),
          FrostedTableColumn('Price', numeric: true),
        ],
        rows: const [
          ['Notebook', '2', '\$12.00'],
          ['Pens', '10', '\$8.50'],
        ],
      ),
      'MaterialApp.router': (context) {
        Widget app() => MaterialApp.router(
          routerConfig: router,
          builder: (context, child) => FrostedHost(child: child!),
        );
        return app;
      },
      'FrostedHost.navigatorOf': (context) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          FrostedHost.navigatorOf(context).push(route);
        });
        return null;
      },
      'FrostedMediaGround': (context) =>
          FrostedMediaGround(child: FrostedAppBar(title: 'Clips')),
      'FrostedIconButton': (context) => FrostedIconButton(
        Icon(FrostedGlyphs.chevronLeft),
        semanticLabel: 'Back to Home',
        onPressed: () => Navigator.of(context).maybePop(),
      ),
      'FrostedIconButton 2': (context) => FrostedIconButton(
        Icon(FrostedGlyphs.bell),
        semanticLabel: 'Notifications',
        onPressed: open,
        style: const FrostedStyle(
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(12)),
            ),
          ),
        ),
      ),
      'FrostedBadgeDot': (context) => FrostedBadgeDot(),
      'FrostedMedia': (context) => FrostedMedia(
        image: NetworkImage(cover),
        seed: 'Lisbon in May',
        aspect: 16 / 9,
        label: 'Lisbon in May',
      ),
      'FrostedMedia 2': (context) => FrostedMedia(
        seed: 'Harbor Transit',
        aspect: 1,
        radius: FrostedCorners.r10,
      ),
      'FrostedLightField': (context) => FrostedLightField(),
      'FrostedMonogram': (context) => FrostedMonogram(
        'Blue Fern Café',
        hue: context.frostedTheme.hues.coral,
      ),
      'FrostedIconMark': (context) => FrostedIconMark(
        Icon(FrostedGlyphs.wallet),
        hue: context.frostedTheme.hues.cyan,
        label: 'Everyday',
      ),
      'FrostedDateBlock': (context) => FrostedDateBlock(DateTime(2026, 11, 1)),
      'FrostedDateBlock 2': (context) => FrostedDateBlock(
        DateTime(2026, 11, 1),
        soon: true,
        hue: context.frostedTheme.hues.periwinkle,
      ),
      'FrostedTag': (context) => FrostedTag(
        'On track',
        icon: Icon(FrostedGlyphs.check),
        tone: FrostedTone.success,
      ),
      'FrostedTag 2': (context) => FrostedTag(
        '·',
        lead: '\$1,259.82',
        figure: '0.53%',
        icon: Icon(FrostedGlyphs.arrowUpRight),
        tone: FrostedTone.success,
      ),
      'FrostedTag 3': (context) =>
          FrostedTag('Credit', variant: FrostedTagVariant.glass),
      'FrostedSwatch': (context) =>
          FrostedSwatch(context.frostedTheme.hues.orchid),
      'FrostedPaletteSwatch': (context) => FrostedRadioGroup<String>(
        labelText: 'Palette',
        value: paletteId,
        onChanged: (id) => setState(() => paletteId = id),
        options: [
          for (final palette in palettes)
            FrostedRadio(
              palette.id,
              palette.label,
              suffix: FrostedPaletteSwatch(palette),
            ),
        ],
      ),
      'FrostedCheckbox': (context) => FrostedCheckbox(
        value: kept,
        semanticLabel: 'Walk 5,000 steps',
        onChanged: (v) => setState(() => kept = v!),
      ),
      'FrostedCheckbox 2': (context) => FrostedCheckbox(
        value: kept,
        semanticLabel: 'Walk 5,000 steps',
        onChanged: keep,
        style: const FrostedStyle(
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(6)),
            ),
          ),
        ),
      ),
      'FrostedOption': (context) => FrostedOption(
        label: 'Dining out',
        hue: t.hue(2).a,
        selected: true,
        onPressed: () => Navigator.of(context).pop('dining'),
      ),
      'FrostedOption 2': (context) => FrostedOption(
        label: 'Weekly',
        selected: true,
        onPressed: pick,
        style: const FrostedStyle(
          fill: WidgetStatePropertyAll(Color(0xFF2F7D5B)),
        ),
      ),
      'FrostedHueDot': (context) => FrostedHueDot(t.hue(0).a),
      'Builder': (context) async {
        const months = [
          FrostedMenuItem('sep', 'September'),
          FrostedMenuItem('oct', 'October'),
        ];
        return Builder(
          builder: (anchor) => FrostedButton.glass(
            'October 2026',
            onPressed: () async {
              final month = await FrostedMenu.show<String>(
                anchor,
                title: 'Spent each month',
                items: months,
              );
            },
          ),
        );
      },
      'FrostedBand': (context) =>
          FrostedBand(412.36, hue: t.hues.orchid, name: 'Groceries'),
      'FrostedSegmentLabel': (context) => FrostedSegmentLabel('You', '\$14.00'),
      'FrostedPaceTick': (context) => FrostedPaceTick(height: 20),
      'FrostedScale': (context) => FrostedScale(
        start: Text('\$0'),
        paceAt: 212,
        paceLabel: 'Budget \$250',
      ),
      'FrostedTrack': (context) => FrostedTrack(
        bands: [
          FrostedBand(20860, hue: t.hues.azure, name: 'Emergency fund'),
          FrostedBand(5460, variant: FrostedBandVariant.left, name: 'to go'),
        ],
      ),
      'FrostedLegendEntry': (context) => FrostedLegendEntry(
        'Emergency fund',
        hue: t.hues.azure,
        amount: 20860,
      ),
      'FrostedLegend': (context) => FrostedLegend(
        variant: FrostedLegendVariant.threeColumns,
        children: [
          FrostedLegendEntry(
            'Emergency fund',
            hue: t.hues.azure,
            amount: 20860,
          ),
        ],
      ),
      'FrostedBar': (context) => FrostedBar(0.71, hue: t.hues.sunset),
      'FrostedMeter': (context) => FrostedMeter(0.92, hue: t.hues.orchid),
      'FrostedDueLine': (context) => FrostedDueLine(
        hue: t.hues.periwinkle,
        start: 'Paid Oct 1',
        end: 'Next due Nov 1',
      ),
      'FrostedDoneMark': (context) => FrostedDoneMark(),
      'FrostedMoney': (context) => FrostedMoney(48210.66),
      'FrostedMoney 2': (context) =>
          FrostedMoney(286.40, size: FrostedMoneySize.regular),
      'FrostedAmount': (context) => FrostedAmount(-10.99),
      'FrostedAmount 2': (context) => FrostedAmount(6248.30, signed: false),
      'FrostedNumberText': (context) => FrostedNumberText('4,000'),
      'FrostedPercent': (context) => FrostedPercent(115),
      'FrostedPercent 2': (context) =>
          FrostedPercent(71, size: FrostedPercentSize.small),
      'FrostedFigure': (context) => FrostedFigure(3214.09, caption: 'Spent'),
      'FrostedFigure 2': (context) =>
          FrostedFigure(6825, caption: 'In', flow: FrostedMoneyFlow.inflow),
      'FrostedStats': (context) => FrostedStats(
        children: [
          FrostedFigure(3214.09, caption: 'Spent'),
          FrostedFigure(285.91, caption: 'Left'),
        ],
      ),
      'FrostedCounter': (context) {
        final balance = 6248.30;
        return FrostedCounter(balance, size: FrostedMoneySize.regular);
      },
      'FrostedNavigationRail': (context) => FrostedNavigationRail(
        items: tabs,
        selectedIndex: index,
        onDestinationSelected: (i) => setState(() => index = i),
      ),
      'FrostedBreadcrumb': (context) => FrostedBreadcrumb(
        items: [
          FrostedBreadcrumbItem('Home', onPressed: home),
          FrostedBreadcrumbItem('Projects', onPressed: projects),
          FrostedBreadcrumbItem('Lighthouse'),
        ],
      ),
      'FrostedPagination': (context) => FrostedPagination(
        pageCount: 12,
        selectedIndex: page,
        onChanged: (p) => setState(() => page = p),
      ),
      'FrostedStepProgress': (context) =>
          FrostedStepProgress(count: 4, currentStep: 1, name: 'Your details'),
      'FrostedPageDots': (context) {
        final controller = own(PageController());
        return FrostedPageDots(
          pageCount: 4,
          selectedIndex: page,
          semanticLabel: 'Welcome',
          onChanged: (i) => controller.animateToPage(i, duration: d, curve: c),
        );
      },
      'FrostedNavItem': (context) => FrostedNavItem(
        Icon(FrostedGlyphs.chartPie),
        'Spending',
        key: ValueKey('open-spending'),
      ),
      'FrostedNavItem.action': (context) => FrostedNavItem.action(
        Icon(FrostedGlyphs.arrowRightLeft),
        'Move',
        actionLabel: 'Move money',
      ),
      'FrostedNavigationBar': (context) => FrostedNavigationBar(
        items: tabs,
        selectedIndex: 0,
        onDestinationSelected: select,
      ),
      'FrostedNavigationBar 2': (context) => FrostedNavigationBar(
        items: tabs,
        style: const FrostedStyle(
          fill: WidgetStatePropertyAll(Color(0xF2FFFFFF)),
        ),
      ),
      'FrostedNavAction': (context) => FrostedNavAction(
        icon: Icon(FrostedGlyphs.arrowRightLeft),
        label: 'Move',
        selected: true,
        onPressed: openMove,
      ),
      'FrostedTime': (context) => const FrostedTime(hour: 9, minute: 30),
      'FrostedWheelPicker': (context) => FrostedWheelPicker<int>(
        semanticLabel: 'Guests',
        options: [for (var n = 1; n <= 12; n++) FrostedSelectOption(n, '$n')],
        value: guests,
        onChanged: (v) => setState(() => guests = v),
      ),
      'FrostedTimePicker': (context) => FrostedTimePicker(
        value: alarm,
        onChanged: (v) => setState(() => alarm = v),
      ),
      'showFrostedTimePicker': (context) {
        WidgetsBinding.instance.addPostFrameCallback((_) async {
          final time = await showFrostedTimePicker(context, initialTime: alarm);
        });
        return null;
      },
      'FrostedDatePicker': (context) => FrostedDatePicker(
        value: due,
        firstDate: DateTime(2026),
        lastDate: DateTime(2027, 12, 31),
        onChanged: (d) => setState(() => due = d),
      ),
      'showFrostedDatePicker': (context) {
        WidgetsBinding.instance.addPostFrameCallback((_) async {
          final day = await showFrostedDatePicker(
            context,
            initialDate: due,
            first: DateTime(2026),
            last: DateTime(2027, 12, 31),
          );
        });
        return null;
      },
      'FrostedPopover': (context) => FrostedPopover(
        semanticLabel: 'Filter',
        builder: (context, controller, _) => FrostedButton.glass(
          'Filter',
          onPressed: () =>
              controller.isOpen ? controller.close() : controller.open(),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            FrostedSwitchRow(
              label: 'Only unread',
              value: unread,
              onChanged: setUnread,
            ),
          ],
        ),
      ),
      'FrostedHoverCard': (context) => FrostedHoverCard(
        content: Text('Maya Chen · Design lead'),
        child: FrostedLink('@maya', link: '@maya', onPressed: openProfile),
      ),
      'FrostedPressable': (context) => FrostedPressable(
        onPressed: open,
        semanticLabel: 'Everyday account',
        radius: 18,
        child: card,
      ),
      'FrostedFocusRing': (context) =>
          FrostedFocusRing(shown: focused, radius: 12, child: face),
      'FrostedPreview': (context) => FrostedPreview(
        presentation: FrostedPresentation.pushed,
        child: const AccountPage(),
      ),
      'FrostedLinearProgressIndicator': (context) =>
          FrostedLinearProgressIndicator(value: 0.6, label: 'Uploading'),
      'FrostedCircularProgressIndicator': (context) =>
          FrostedCircularProgressIndicator(value: 0.25, label: 'Syncing'),
      'FrostedSkeleton': (context) => TickerMode(
        enabled: false,
        child: FrostedSkeleton(width: 120, height: 16),
      ),
      'FrostedSkeleton.text': (context) =>
          TickerMode(enabled: false, child: FrostedSkeleton.text(lines: 3)),
      'FrostedSkeleton.circle': (context) =>
          TickerMode(enabled: false, child: FrostedSkeleton.circle(size: 40)),
      'showFrostedDialog': (context) {
        WidgetsBinding.instance.addPostFrameCallback((_) async {
          final ok = await showFrostedDialog<bool>(
            context,
            builder: (context) => FrostedDialog(
              title: 'Delete this note?',
              confirmLabel: 'Delete',
              cancelLabel: 'Cancel',
              isDestructiveAction: true,
              onConfirm: () => Navigator.pop(context, true),
              onCancel: () => Navigator.pop(context, false),
            ),
          );
        });
        return null;
      },
      'Builder 2': (context) => Builder(
        builder: (anchor) => FrostedIconButton(
          Icon(FrostedGlyphs.more),
          semanticLabel: 'More',
          onPressed: () async {
            final v = await showFrostedMenu<String>(
              anchor,
              items: const [
                FrostedMenuItem('rename', 'Rename'),
                FrostedMenuItem('delete', 'Delete'),
              ],
            );
          },
        ),
      ),
      'showFrostedSnackBar': (context) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          showFrostedSnackBar(
            context,
            'Saved to Drafts',
            actionLabel: 'Undo',
            onAction: undo,
          );
        });
        return null;
      },
      'showFrostedActionSheet': (context) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          showFrostedActionSheet<void>(
            context,
            builder: (context) => FrostedActionSheet(
              title: 'This photo',
              actions: [
                FrostedActionSheetAction('Share', onPressed: share),
                FrostedActionSheetAction(
                  'Delete',
                  isDestructiveAction: true,
                  onPressed: delete,
                ),
              ],
            ),
          );
        });
        return null;
      },
      'showFrostedActionSheet 2': (context) {
        WidgetsBinding.instance.addPostFrameCallback((_) async {
          final pick = await showFrostedActionSheet<String>(
            context,
            builder: (context) => FrostedActionSheet<String>(
              actions: const [
                FrostedActionSheetAction('Camera', value: 'camera'),
                FrostedActionSheetAction('Library', value: 'library'),
              ],
            ),
          );
        });
        return null;
      },
      'FrostedTooltip': (context) => FrostedTooltip(
        message: 'Copy link',
        child: FrostedIconButton(
          Icon(FrostedGlyphs.share),
          semanticLabel: 'Copy link',
          onPressed: copy,
        ),
      ),
      'FrostedTooltip 2': (context) => FrostedTooltip(
        message: 'Copy the link',
        style: const FrostedStyle(
          fill: WidgetStatePropertyAll(Color(0xFF26215C)),
        ),
        child: copyButton,
      ),
      'Navigator': (context) => Navigator(
        pages: [FrostedPage<void>(name: 'account', child: AccountPage())],
        onDidRemovePage: (page) {},
      ),
      'FrostedScaffold': (context) => FrostedScaffold(
        topBar: const FrostedAppBar(title: 'Spending', caption: 'October 2026'),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: tiles,
        ),
      ),
      'FrostedScrollArea': (context) {
        final scroll = own(ScrollController());
        return FrostedScrollArea(
          controller: scroll,
          child: ListView(controller: scroll, children: rows),
        );
      },
      'FrostedResizable': (context) => FrostedResizable(
        first: list,
        second: detail,
        initialFraction: .35,
        minFirst: 240,
      ),
      'FrostedCarouselView': (context) => FrostedCarouselView(
        height: 200,
        children: [for (final p in photos) Image.asset(p)],
      ),
      'FrostedReorderableListView': (context) =>
          FrostedReorderableListView<String>(
            items: tasks,
            labelOf: (t) => t,
            onReorder: (from, to) =>
                setState(() => tasks.insert(to, tasks.removeAt(from))),
            itemBuilder: (context, t) => Text(t),
          ),
      'FrostedRefreshIndicator': (context) => FrostedRefreshIndicator(
        onRefresh: reload,
        child: ListView(children: rows),
      ),
      'FrostedSheetHead': (context) => FrostedSheetHead(
        title: 'Category',
        close: FrostedIconButton(
          Icon(FrostedGlyphs.close),
          semanticLabel: RawWidgetsLocalizations.of(context).closeButtonLabel,
          size: FrostedIconButtonSize.small,
          onPressed: close,
        ),
      ),
      'FrostedSheetShell': (context) {
        const amount = Text('Amount');
        return FrostedSheetShell(
          title: 'Add money',
          foot: [FrostedButton('Add \$250', onPressed: add)],
          children: [amount, chips, from],
        );
      },
      'FrostedSheetCard': (context) => FrostedSheetCard(
        child: FrostedSheetShell(title: 'Category', children: options),
      ),
      'FrostedSheet.show': (context) {
        const options = Text('Groceries');
        WidgetsBinding.instance.addPostFrameCallback((_) async {
          final picked = await FrostedSheet.show<String>(
            context,
            title: 'Category',
            builder: (context) => [options],
          );
        });
        return null;
      },
      'FrostedSheet.showSide': (context) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          FrostedSheet.showSide<void>(
            context,
            title: 'Filters',
            builder: (context) => [
              FrostedSwitchRow(
                label: 'Only unread',
                value: unread,
                onChanged: setUnread,
              ),
            ],
          );
        });
        return null;
      },
      'showFrostedBottomSheet': (context) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          showFrostedBottomSheet<void>(
            context,
            builder: (context) => FrostedBottomSheet(
              title: 'Share',
              actions: [FrostedButton('Copy link', onPressed: copy)],
              child: shareTargets,
            ),
          );
        });
        return null;
      },
      'showFrostedBottomSheet 2': (context) {
        const options = Text('Newest first');
        WidgetsBinding.instance.addPostFrameCallback((_) async {
          final choice = await showFrostedBottomSheet<String>(
            context,
            builder: (context) =>
                FrostedBottomSheet(title: 'Sort by', child: options),
          );
        });
        return null;
      },
      'Navigator 2': (context) => Navigator(
        pages: [
          FrostedSheetPage<void>(
            name: 'goal-new',
            drawer: true,
            child: NewGoalPage(),
          ),
        ],
        onDidRemovePage: (page) {},
      ),
      'FrostedNavigationDrawer': (context) => FrostedNavigationDrawer(
        items: tabs,
        selectedIndex: 0,
        onDestinationSelected: select,
        brand: 'Harbor',
      ),
      'FrostedSidebarAction': (context) => FrostedSidebarAction(
        icon: Icon(FrostedGlyphs.arrowRightLeft),
        label: 'Move money',
        onPressed: openMove,
      ),
      'FrostedRangeSlider': (context) => FrostedRangeSlider(
        values: const RawRangeValues(20, 80),
        max: 100,
        onChanged: (v) => setState(() => price = v),
        startLabel: 'Lowest price',
        endLabel: 'Highest price',
      ),
      'FrostedSlider': (context) => FrostedSlider(
        value: alertAt,
        min: 0,
        max: 100,
        divisions: 20,
        semanticLabel: 'Alert at',
        semanticFormatterCallback: (v) => '\${v.round()}% of budget',
        onChanged: setAlertAt,
        onChangeEnd: saveAlertAt,
      ),
      'FrostedSlider 2': (context) => FrostedSlider(
        value: volume,
        onChanged: setVolume,
        semanticLabel: 'Volume',
        style: const FrostedStyle(
          fill: WidgetStatePropertyAll(Color(0xFF5B5BD6)),
        ),
      ),
      'FrostedLoadingState': (context) => TickerMode(
        enabled: false,
        child: FrostedLoadingState(message: 'Loading your accounts'),
      ),
      'FrostedErrorState': (context) => FrostedErrorState(
        title: "Couldn't load your accounts",
        message: 'Check your connection, then try again.',
        onRetry: reload,
      ),
      'FrostedStatusView.loading': (context) => TickerMode(
        enabled: false,
        child: FrostedStatusView.loading(message: 'Loading your files'),
      ),
      'FrostedStatusView.error': (context) => FrostedStatusView.error(
        title: "Couldn't load your files",
        message: 'Check your connection, then try again.',
        onRetry: reload,
      ),
      'FrostedStatusView.success': (context) => FrostedStatusView.success(
        title: 'Sent',
        message: 'Ines will see it in her inbox.',
        action: FrostedButton('Done', onPressed: close),
      ),
      'FrostedEmptyState': (context) => FrostedEmptyState(
        title: 'No results for “sushi”',
        body: 'Only money that came in is searched while Money in is on.',
        actionLabel: 'Clear filters',
        actionIcon: Icon(FrostedGlyphs.close),
        onAction: clear,
      ),
      'FrostedSpectrumArt': (context) => FrostedSpectrumArt(),
      'FrostedListSection': (context) => FrostedListSection(
        title: 'Members',
        aside: '3 people',
        rows: [row, row],
      ),
      'FrostedCard': (context) => FrostedCard(child: Text('On pace')),
      'FrostedCard.record': (context) =>
          FrostedCard.record(hue: t.hues.cyan, child: body),
      'FrostedCard 2': (context) => FrostedCard(
        style: const FrostedStyle(
          padding: WidgetStatePropertyAll(EdgeInsets.all(24)),
        ),
        child: Text('On pace'),
      ),
      'FrostedCardHeader': (context) => FrostedCardHeader(
        'Transactions',
        trailing: Text('32 in October', style: t.textTheme.bodySmall),
      ),
      'FrostedSectionHeader': (context) =>
          FrostedSectionHeader('Accounts', aside: '5 accounts'),
      'FrostedListTile': (context) => FrostedListTile(
        leading: FrostedMonogram('Blue Fern Café', hue: t.hues.coral),
        title: 'Blue Fern Café',
        meta: 'Dining out · 8:12 AM',
        trailing: const FrostedAmount(-6.75),
        onPressed: open,
      ),
      'FrostedListTile 2': (context) => FrostedListTile(
        title: 'Notifications',
        style: const FrostedStyle(
          padding: WidgetStatePropertyAll(EdgeInsets.symmetric(vertical: 10)),
        ),
      ),
      'FrostedListTile 3': (context) => FrostedListTile(
        title: 'Write the brief',
        selected: true,
        onPressed: open,
        action: FrostedIconButton(
          Icon(FrostedGlyphs.more),
          semanticLabel: 'Actions',
          onPressed: menu,
        ),
      ),
      'FrostedRowEnd': (context) => FrostedRowEnd(
        amount: const FrostedAmount(-6.75),
        note: 'Pending',
        noteIcon: Icon(FrostedGlyphs.clock),
      ),
      'FrostedRowGroup': (context) => FrostedRowGroup(children: [row, row]),
      'FrostedMonthDivider': (context) => FrostedMonthDivider('September 2026'),
      'FrostedKeyValue': (context) => FrostedKeyValue(
        label: 'Held in',
        value: 'Savings ·· 9015',
        onPressed: openSavings,
      ),
      'FrostedDescriptionList': (context) => FrostedDescriptionList(
        children: [
          FrostedKeyValue(label: 'Status', value: 'Pending'),
          FrostedKeyValue(label: 'Card', value: 'Harbor Card ·· 7730'),
        ],
      ),
      'FrostedSuggestion': (context) => FrostedSuggestion(
        icon: Icon(FrostedGlyphs.sparkles),
        title: r'Suggested $275',
        subtitle: 'Your September and October average',
        hue: t.hues.coral,
      ),
      'FrostedNote': (context) => FrostedNote(
        lead: FrostedMonogram('Northwind Studio'),
        title: 'Invoice paid',
        body: 'Northwind Studio paid invoice 1042.',
        when: 'Fri, Oct 23 · 6:31 AM',
        onPressed: open,
      ),
      'FrostedNoteHero': (context) => FrostedNoteHero(
        mark: const FrostedIconMark(
          Icon(FrostedGlyphs.receipt),
          size: FrostedMarkSize.large,
        ),
        when: 'New · Today · 9:00 AM',
        title: 'Rent is due in 4 days',
        body: r'$1,150.00 to Linden Court Apartments on Nov 1.',
        action: 'See your bills',
        onPressed: openBills,
      ),
      'FrostedNudge': (context) => FrostedNudge(
        r'Add $110 to stay on track.',
        action: FrostedButton(
          r'Add $110',
          size: FrostedButtonSize.small,
          onPressed: add,
        ),
      ),
      'FrostedNudge 2': (context) =>
          FrostedNudge(r'On track for next October at $100 a month.', ok: true),
      'FrostedBanner': (context) => FrostedBanner(
        icon: Icon(FrostedGlyphs.snowflake),
        title: 'Your card is frozen',
        body: 'New purchases and cash withdrawals are declined.',
      ),
      'FrostedSwipeActions': (context) => FrostedSwipeActions(
        trailing: [
          FrostedSwipeAction(
            label: 'Delete',
            icon: Icon(FrostedGlyphs.delete),
            tone: FrostedSwipeTone.destructive,
            onPressed: delete,
          ),
        ],
        fullSwipe: true,
        child: row,
      ),
      'FrostedTabBar': (context) => FrostedTabBar(
        tabs: const ['Spending', 'Income', 'Transfers'],
        selectedIndex: tab,
        expand: true,
        onChanged: setTab,
      ),
      'FrostedTabBar 2': (context) => FrostedTabBar(
        tabs: const ['Overview', 'Activity'],
        selectedIndex: tab,
        onChanged: setTab,
        style: FrostedStyle(
          fill: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? const Color(0xFFE8E6FF)
                : null,
          ),
        ),
      ),
      'FrostedToast.show': (context) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          FrostedToast.show(
            context,
            'Moved to Groceries',
            actionLabel: 'Undo',
            onAction: undo,
          );
        });
        return null;
      },
      'FrostedSnackBar': (context) => FrostedSnackBar(
        'Moved to Groceries',
        actionLabel: 'Undo',
        onAction: undo,
      ),
      'FrostedSnackBar 2': (context) => FrostedSnackBar(
        'Saved',
        style: const FrostedStyle(
          fill: WidgetStatePropertyAll(Color(0xFF1E2A3A)),
        ),
      ),
      'FrostedToggleGroup': (context) => FrostedToggleGroup<String>(
        semanticLabel: 'Text style',
        multiSelectionEnabled: true,
        segments: const [
          FrostedButtonSegment('b', 'Bold'),
          FrostedButtonSegment('i', 'Italic'),
        ],
        selected: styles,
        onSelectionChanged: (v) => setState(() => styles = v),
      ),
      'FrostedSplitButton': (context) => FrostedSplitButton(
        label: 'Save',
        onPressed: save,
        actions: [
          FrostedSplitAction(label: 'Save as…', onPressed: saveAs),
          FrostedSplitAction(label: 'Save all', onPressed: saveAll),
        ],
      ),
      'FrostedBack': (context) => FrostedBack(
        label: 'Activity',
        onPressed: () => Navigator.of(context).maybePop(),
      ),
      'FrostedAppBar': (context) =>
          FrostedAppBar(title: 'Spending', caption: 'October 2026'),
      'FrostedAppBar 2': (context) =>
          FrostedAppBar(title: 'Account', backLabel: 'Home'),
      'FrostedAppBar.greeting': (context) => FrostedAppBar.greeting(
        title: 'Good evening, Maren',
        subtitle: 'Wednesday, October 28',
      ),
      'FrostedWeekStrip': (context) => FrostedWeekStrip(
        start: DateTime(2026, 10, 26),
        days: const [
          FrostedDayStatus.complete,
          FrostedDayStatus.complete,
          FrostedDayStatus.missed,
          FrostedDayStatus.current,
          FrostedDayStatus.upcoming,
          FrostedDayStatus.upcoming,
          FrostedDayStatus.upcoming,
        ],
        onChanged: toggle,
      ),
      'FrostedWordmark': (context) => FrostedWordmark('Harbor'),
      'FrostedWordmark 2': (context) =>
          FrostedWordmark('Northlight', glyph: Icon(FrostedGlyphs.sparkles)),
      'FrostedWordmark 3': (context) =>
          FrostedWordmark('Shelf', logo: FlutterLogo()),
      'FrostedMark': (context) =>
          FrostedMark(glyph: Icon(FrostedGlyphs.triangle)),
      'TextField': (context) => TextField(
        selectionControls: FrostedTextSelectionControls.of(
          defaultTargetPlatform,
        ),
      ),
      'TextField 2': (context) =>
          TextField(contextMenuBuilder: FrostedTextContextMenu.editable),
      'FontLoader': (context) {
        Future<void> load() async {
          final loader = FontLoader(frostedFontFamily('DMSans'))
            ..addFont(bytes);
          await loader.load();
        }

        return load;
      },
      'Future': (context) {
        Future<void> main() async {
          WidgetsFlutterBinding.ensureInitialized();
          await frostedLoadFonts();
          runApp(const MyApp());
        }

        return main;
      },
      'FrostedIconButton 3': (context) => FrostedIconButton(
        Icon(FrostedGlyphs.back),
        semanticLabel: 'Back',
        onPressed: pop,
      ),
      'FrostedScaffold 2': (context) => FrostedScaffold(
        scroll: false,
        topBar: const FrostedAppBar(title: 'Inventory'),
        body: const FrostedInventoryGallery(),
      ),
      'FrostedThemeData.opal 2': (context) {
        final theme = FrostedThemeData.opal().copyWith(
          density: FrostedDensity.compact,
        );
        return null;
      },
      'FrostedThemeData.opal 3': (context) {
        final theme = FrostedThemeData.opal().copyWith(
          typeface: const FrostedTypeface(display: 'DMSans'),
        );
        return null;
      },
      'MaterialApp': (context) {
        const home = SizedBox();
        return MaterialApp(
          localizationsDelegates: const [
            FrostedLocalizations.delegate,
            RawWidgetsLocalizations.delegate,
          ],
          home: home,
        );
      },
      'FrostedMotion.of': (context) {
        final motion = FrostedMotion.of(context);
        AnimatedOpacity(
          opacity: shown ? 1 : 0,
          duration: motion.base,
          curve: motion.curve,
          child: child,
        );
        return null;
      },
      'Column': (context) => Column(
        children: [
          title,
          const SizedBox.square(dimension: FrostedSpacing.s12),
          body,
        ],
      ),
      'FrostedTheme': (context) => FrostedTheme(
        data: FrostedThemeData(density: FrostedDensity.compact),
        child: app,
      ),
      'FrostedThemeData.from': (context) {
        final theme = FrostedThemeData.from(accent: const Color(0xFF0A7CFF));
        return null;
      },
      'FrostedThemeData.fontFamilyFallback': (context) =>
          FrostedThemeData(fontFamilyFallback: const ['NotoSansJP']),
      'FrostedThemeData.opal 4': (context) {
        final theme = FrostedThemeData.opal().copyWith(
          colorScheme: FrostedThemeData.opal().colorScheme.copyWith(
            accent: const Color(0xFF3A5BD9),
          ),
          density: FrostedDensity.compact,
        );
        return null;
      },
      'MaterialApp 2': (context) {
        const home = SizedBox();
        return MaterialApp(
          builder: (context, child) =>
              FrostedTheme(data: FrostedThemeData.opal(), child: child!),
          home: home,
        );
      },
      'MaterialApp 3': (context) {
        const home = SizedBox();
        return MaterialApp(
          theme: ThemeData(
            pageTransitionsTheme: const PageTransitionsTheme(
              builders: frostedPageTransitions,
            ),
          ),
          builder: (context, child) =>
              FrostedTheme(data: FrostedThemeData.opal(), child: child!),
          home: home,
        );
      },
      'AnimatedFrostedTheme': (context) {
        const page = SizedBox();
        return AnimatedFrostedTheme(
          data: FrostedThemeData.opal(
            dark ? Brightness.dark : Brightness.light,
          ),
          child: page,
        );
      },
    },
  );
}
