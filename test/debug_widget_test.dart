import 'dart:ui' as ui;

import 'package:debug_widget_outline/debug_widget_outline.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

const _frame = Key('capture');
const _red = 0xf44336ff;
const _blue = Color(0xff0000ff);

Widget _scene({
  int? depth = 0,
  bool enabled = true,
  bool showSize = false,
  Color color = const Color(0xfff44336),
  double width = 1,
  Widget child = const Padding(
    padding: EdgeInsets.all(10),
    child: Padding(padding: EdgeInsets.all(5), child: SizedBox.expand()),
  ),
}) => Directionality(
  textDirection: TextDirection.ltr,
  child: Center(
    child: RepaintBoundary(
      key: _frame,
      child: SizedBox(
        width: 200,
        height: 100,
        child: DebugWidget(
          maxDepth: depth,
          enabled: enabled,
          showSize: showSize,
          color: color,
          strokeWidth: width,
          child: child,
        ),
      ),
    ),
  ),
);

Future<int Function(int, int)> _pixels(WidgetTester tester) async {
  final box = tester.renderObject<RenderRepaintBoundary>(find.byKey(_frame));
  final data = await tester.runAsync(() async {
    final image = await box.toImage();
    try {
      return await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    } finally {
      image.dispose();
    }
  });
  return (x, y) => data!.getUint32((y * 200 + x) * 4);
}

void main() {
  testWidgets('defaults to one red outline inside the wrapper bounds', (
    tester,
  ) async {
    await tester.pumpWidget(_scene());
    final pixel = await _pixels(tester);
    expect(pixel(0, 50), _red);
    expect(pixel(199, 50), _red);
    expect(pixel(1, 50), 0);
    expect(pixel(10, 50), 0);
    expect(tester.getSize(find.byType(DebugWidget)), const Size(200, 100));
  });

  testWidgets('depth counts render edges and null reaches the innermost box', (
    tester,
  ) async {
    await tester.pumpWidget(_scene(depth: 1));
    var pixel = await _pixels(tester);
    expect(pixel(10, 50), _red);
    expect(pixel(15, 50), 0);
    await tester.pumpWidget(_scene(depth: null));
    pixel = await _pixels(tester);
    expect(pixel(15, 50), _red);
  });

  testWidgets(
    'style changes repaint a constant child and disabled clears ink',
    (tester) async {
      await tester.pumpWidget(_scene());
      await tester.pumpWidget(_scene(color: _blue, width: 3));
      var pixel = await _pixels(tester);
      expect(pixel(2, 50), 0x0000ffff);
      expect(pixel(3, 50), 0);
      await tester.pumpWidget(_scene(enabled: false, color: _blue, width: 3));
      pixel = await _pixels(tester);
      expect(pixel(0, 50), 0);
    },
  );

  testWidgets('size badge can be enabled independently', (tester) async {
    await tester.pumpWidget(_scene(showSize: true));
    expect((await _pixels(tester))(2, 3), _red);
    await tester.pumpWidget(_scene());
    expect((await _pixels(tester))(2, 3), 0);
  });

  testWidgets('descendant coordinates include paint transforms', (
    tester,
  ) async {
    await tester.pumpWidget(
      _scene(
        depth: null,
        child: Transform.translate(
          offset: const Offset(23, 0),
          child: const SizedBox.expand(),
        ),
      ),
    );
    final pixel = await _pixels(tester);
    expect(pixel(23, 50), _red);
    expect(pixel(22, 50), 0);
  });

  testWidgets('offstage descendants do not leak outlines', (tester) async {
    await tester.pumpWidget(
      _scene(
        depth: null,
        child: const Offstage(
          child: Padding(padding: EdgeInsets.all(17), child: SizedBox.expand()),
        ),
      ),
    );
    expect((await _pixels(tester))(17, 50), 0);
  });

  testWidgets('toggling preserves state, hit testing and semantics', (
    tester,
  ) async {
    var taps = 0;
    Widget button() => StatefulBuilder(
      builder: (context, update) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => update(() => taps++),
        child: Text('Count $taps'),
      ),
    );
    await tester.pumpWidget(_scene(child: button()));
    final state = tester.state(find.byType(StatefulBuilder));
    await tester.tap(find.text('Count 0'));
    await tester.pump();
    await tester.pumpWidget(_scene(enabled: false, child: button()));
    expect(tester.state(find.byType(StatefulBuilder)), same(state));
    expect(find.bySemanticsLabel('Count 1'), findsOneWidget);
  });

  testWidgets('small and empty boxes can be inspected', (tester) async {
    for (final side in [0.0, 1.0, 5.0]) {
      await tester.pumpWidget(
        Center(
          child: DebugWidget(
            showSize: true,
            strokeWidth: 3,
            child: SizedBox.square(dimension: side),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
    }
  });

  test('invalid stroke widths and negative depths are rejected in debug', () {
    for (final width in [0.0, -1.0, double.infinity, double.nan]) {
      expect(
        () => DebugWidget(strokeWidth: width, child: const SizedBox()),
        throwsAssertionError,
      );
    }
    expect(
      () => DebugWidget(maxDepth: -1, child: const SizedBox()),
      throwsAssertionError,
    );
  });
}
