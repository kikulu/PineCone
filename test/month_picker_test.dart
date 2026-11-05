import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pinecone/theme/app_theme.dart';
import 'package:pinecone/ui/flow/flow_page.dart';

void main() {
  testWidgets('年月選擇：切換年份後點月份，回傳該年該月', (tester) async {
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    DateTime? picked;
    await tester.pumpWidget(MaterialApp(
      theme: buildTheme(Palette.pineconeLight),
      home: Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: TextButton(
              onPressed: () async {
                picked = await showModalBottomSheet<DateTime>(
                  context: context,
                  builder: (_) => MonthPickerSheet(initial: DateTime(2026, 11), withData: const {'2025-03'}),
                );
              },
              child: const Text('open'),
            ),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('2026年'), findsOneWidget);

    await tester.tap(find.byTooltip('上一年'));
    await tester.pump();
    expect(find.text('2025年'), findsOneWidget);

    await tester.tap(find.text('3月'));
    await tester.pumpAndSettle();
    expect(picked, DateTime(2025, 3));
  });
}
