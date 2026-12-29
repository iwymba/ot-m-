import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:channel_manager/main.dart';
import 'package:channel_manager/widgets/app_shell.dart';

void main() {
  Future<void> openPage(WidgetTester tester, String label) async {
    await tester.tap(find.byTooltip('Menu'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(of: find.byType(Drawer), matching: find.text(label)),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('every screen builds on a phone without errors', (tester) async {
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const ChannelManagerApp());
    await tester.pumpAndSettle();
    expect(find.text('Dashboard'), findsWidgets);
    expect(find.text('Revenue analytics'), findsOneWidget);

    for (final d in destinations.skip(1)) {
      await openPage(tester, d.label);
      expect(tester.takeException(), isNull, reason: d.label);
    }

    // Week-by-room calendar view.
    await openPage(tester, 'Calendar');
    await tester.tap(find.text('Week by room'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('desktop layout shows the side panel', (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const ChannelManagerApp());
    await tester.pumpAndSettle();
    expect(find.byTooltip('Menu'), findsNothing);
    expect(find.text('Channels'), findsWidgets);
  });
}
