import 'package:debug_widget_outline/debug_widget_outline.dart';
import 'package:debug_widget_outline_example/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('the lab updates depth and preserves the preview count', (
    tester,
  ) async {
    await tester.pumpWidget(const LayoutLab());
    DebugWidget preview() => tester.widget(find.byType(DebugWidget));
    expect(preview().maxDepth, 1);
    await tester.tap(find.text('All'));
    await tester.pumpAndSettle();
    expect(preview().maxDepth, isNull);
    await tester.tap(find.text('Taps · 0'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Show outlines'));
    await tester.pumpAndSettle();
    expect(preview().enabled, isFalse);
    expect(find.text('Taps · 1'), findsOneWidget);
  });
}
