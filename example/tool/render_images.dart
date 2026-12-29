// Renders the README images from the real widget and the example app.
// `flutter test` would replace the text of the size badge with blocks, so run
// it as an app from the example directory and press q when it is done:
//
// FLUTTER_ROOT=<path to Flutter> flutter run -d flutter-tester --show-test-device tool/render_images.dart
// ffmpeg -y -framerate 25 -i build/readme/lab/%04d.png -vf "scale=720:-1:flags=lanczos,split[a][b];[a]palettegen=max_colors=96:stats_mode=diff[p];[b][p]paletteuse=dither=none:diff_mode=rectangle" ../docs/images/layout-lab.gif
import 'dart:io';
import 'dart:ui' as ui;

import 'package:debug_widget_outline/debug_widget_outline.dart';
import 'package:debug_widget_outline_example/main.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _green = Color(0xFF75DFB4);
const _yellow = Color(0xFFF5C451);
const _red = Color(0xFFFF9B8A);

void main() {
  AutomatedTestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    final fonts =
        '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts';
    Future<ByteData> read(String name) async =>
        ByteData.sublistView(await File('$fonts/$name').readAsBytes());
    final roboto = FontLoader('Roboto');
    for (final style in ['Regular', 'Medium', 'Bold']) {
      roboto.addFont(read('Roboto-$style.ttf'));
    }
    await roboto.load();
    await (FontLoader(
      'MaterialIcons',
    )..addFont(read('MaterialIcons-Regular.otf'))).load();
  });

  testWidgets('depth', (tester) async {
    await _still(tester, 'depth', const Size(960, 230), [
      for (final (label, depth) in [
        ('maxDepth: 0', 0),
        ('maxDepth: 2', 2),
        ('maxDepth: null', null),
      ])
        _Panel(
          label: label,
          child: DebugWidget(
            color: _red,
            strokeWidth: 2,
            maxDepth: depth,
            child: const _Delivery(),
          ),
        ),
    ]);
  });

  testWidgets('compare', (tester) async {
    await _still(tester, 'compare', const Size(960, 190), [
      const _Panel(
        label: 'Two boxes, two colors',
        child: DebugWidget(
          color: _green,
          strokeWidth: 2,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 40, vertical: 16),
            child: DebugWidget(
              color: _yellow,
              strokeWidth: 2,
              child: Text('Order total', style: TextStyle(fontSize: 22)),
            ),
          ),
        ),
      ),
      const _Panel(
        label: 'The width that Expanded assigns',
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 24),
          child: Row(
            children: [
              SizedBox(
                width: 80,
                child: Text('Total', style: TextStyle(fontSize: 22)),
              ),
              Expanded(
                child: DebugWidget(
                  color: _green,
                  strokeWidth: 2,
                  showSize: true,
                  child: SizedBox(
                    height: 64,
                    child: Center(
                      child: Text('€24.00', style: TextStyle(fontSize: 22)),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ]);
  });

  testWidgets('layout lab', (tester) async {
    debugDisableShadows = false;
    final lab = await _Lab.start(tester);
    final sliders = find.byType(Slider);
    Future<void> tap(String text) => lab.tap(find.text(text));
    await lab.slide(sliders.last, 200);
    await tap('Root');
    await tap('All');
    await tap('One level');
    await tap('Taps · 0');
    await tap('Taps · 1');
    await lab.tap(find.byType(Switch).first);
    await lab.tap(find.byType(Switch).first);
    await lab.slide(sliders.last, -200);
    await lab.hold(20);
    debugDisableShadows = true;
  });
}

Future<void> _save(WidgetTester tester, String path) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byType(RepaintBoundary).first,
  );
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 2);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    final file = await File(path).create(recursive: true);
    await file.writeAsBytes(bytes!.buffer.asUint8List());
  });
}

void _resize(WidgetTester tester, Size size) {
  tester.view.devicePixelRatio = 2;
  tester.view.physicalSize = size * 2;
  addTearDown(tester.view.reset);
}

Future<void> _still(
  WidgetTester tester,
  String name,
  Size size,
  List<Widget> panels,
) async {
  _resize(tester, size);
  await tester.pumpWidget(
    RepaintBoundary(
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          brightness: Brightness.dark,
          scaffoldBackgroundColor: const Color(0xFF14171D),
        ),
        home: Scaffold(
          body: Row(
            children: [for (final panel in panels) Expanded(child: panel)],
          ),
        ),
      ),
    ),
  );
  await _save(tester, '../docs/images/$name.png');
}

class _Panel extends StatelessWidget {
  const _Panel({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 24),
    child: Column(
      children: [
        Expanded(child: Center(child: child)),
        Text(
          label,
          style: const TextStyle(fontSize: 17, color: Color(0xFFB5C3D6)),
        ),
      ],
    ),
  );
}

class _Delivery extends StatelessWidget {
  const _Delivery();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.all(18),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.local_shipping_outlined, size: 40),
        SizedBox(width: 18),
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Delivery', style: TextStyle(fontSize: 22)),
            SizedBox(height: 8),
            Text('Tomorrow, 9:00', style: TextStyle(fontSize: 16)),
          ],
        ),
      ],
    ),
  );
}

/// Drives the example app with a visible pointer and saves every frame.
class _Lab {
  _Lab(this.tester);

  static const _size = Size(480, 720);

  final WidgetTester tester;
  final _pointer = ValueNotifier((const Offset(440, 40), false));
  int _count = 0;

  static Future<_Lab> start(WidgetTester tester) async {
    _resize(tester, _size);
    final lab = _Lab(tester);
    await tester.pumpWidget(
      RepaintBoundary(
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Stack(
            children: [
              const LayoutLab(),
              IgnorePointer(child: _PointerDot(lab._pointer)),
            ],
          ),
        ),
      ),
    );
    await lab.hold(15);
    return lab;
  }

  Future<void> tap(Finder target) async {
    await _move(tester.getCenter(target), 14);
    final gesture = await _press();
    await hold(3);
    await _release(gesture);
    await hold(22);
  }

  Future<void> slide(Finder slider, double distance) async {
    final box = tester.getRect(slider);
    final value = tester.widget<Slider>(slider);
    final fraction = (value.value - value.min) / (value.max - value.min);
    // The track is inset by the radius of the thumb's overlay.
    final thumb = Offset(
      box.left + 24 + (box.width - 48) * fraction,
      box.center.dy,
    );
    await _move(thumb, 14);
    final gesture = await _press();
    for (var i = 1; i <= 35; i++) {
      final progress = Curves.easeInOut.transform(i / 35);
      // The slider moves down while the preview above it grows.
      final position = Offset(
        thumb.dx + distance * progress,
        tester.getCenter(slider).dy,
      );
      _pointer.value = (position, true);
      await gesture.moveTo(position);
      await hold(1);
    }
    await _release(gesture);
    await hold(12);
  }

  Future<TestGesture> _press() {
    _pointer.value = (_pointer.value.$1, true);
    return tester.startGesture(_pointer.value.$1);
  }

  Future<void> _release(TestGesture gesture) {
    _pointer.value = (_pointer.value.$1, false);
    return gesture.up();
  }

  Future<void> _move(Offset to, int frames) async {
    final (from, _) = _pointer.value;
    for (var i = 1; i <= frames; i++) {
      final progress = Curves.easeInOut.transform(i / frames);
      final position = Offset.lerp(from, to, progress)!;
      _pointer.value = (position, false);
      await hold(1);
    }
  }

  Future<void> hold(int frames) async {
    for (var i = 0; i < frames; i++) {
      await tester.pump(const Duration(milliseconds: 40));
      final number = '${_count++}'.padLeft(4, '0');
      await _save(tester, 'build/readme/lab/$number.png');
    }
  }
}

class _PointerDot extends StatelessWidget {
  const _PointerDot(this.pointer);

  final ValueNotifier<(Offset, bool)> pointer;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: pointer,
    builder: (context, value, _) {
      final (position, pressed) = value;
      final size = pressed ? 24.0 : 32.0;
      return Stack(
        children: [
          Positioned(
            left: position.dx - size / 2,
            top: position.dy - size / 2,
            width: size,
            height: size,
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.black.withValues(alpha: pressed ? 0.5 : 0.2),
                border: Border.all(color: Colors.white, width: 2),
              ),
            ),
          ),
        ],
      );
    },
  );
}
