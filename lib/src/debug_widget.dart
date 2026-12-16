import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Outlines [child] in debug builds without changing its layout or hit targets.
///
/// Set [maxDepth] to include descendants. This counts render tree edges,
/// including proxy objects, so several outlines can coincide. The overlay
/// samples geometry when this wrapper paints. Independently repainting layers
/// may change between samples.
///
/// Place the wrapper inside parent-data widgets such as [Expanded].
class DebugWidget extends StatelessWidget {
  /// Creates a local outline. By default only the wrapped box is marked.
  const DebugWidget({
    super.key,
    required this.child,
    this.color = const Color(0xFFF44336),
    this.strokeWidth = 1,
    this.enabled = true,
    this.maxDepth = 0,
    this.showSize = false,
  }) : assert(strokeWidth > 0 && strokeWidth < double.infinity),
       assert(maxDepth == null || maxDepth >= 0);

  /// The box subtree to inspect.
  final Widget child;

  /// Color shared by outlines and the size label background.
  final Color color;

  /// Finite positive line width in logical pixels.
  final double strokeWidth;

  /// Switches the overlay on and off without replacing the child's state.
  ///
  /// Profile and release builds always return [child] directly.
  final bool enabled;

  /// Maximum render depth, starting at zero for [child].
  ///
  /// A null value visits the full painted subtree and can be expensive.
  final int? maxDepth;

  /// Shows the root width and height in logical pixels when the label fits.
  final bool showSize;

  @override
  Widget build(BuildContext context) {
    if (!kDebugMode) return child;
    return _OverlayBox(options: this);
  }
}

class _OverlayBox extends SingleChildRenderObjectWidget {
  _OverlayBox({required this.options}) : super(child: options.child);

  final DebugWidget options;

  @override
  _OutlineRenderBox createRenderObject(BuildContext context) =>
      _OutlineRenderBox(options);

  @override
  void updateRenderObject(
    BuildContext context,
    _OutlineRenderBox renderObject,
  ) {
    renderObject.options = options;
  }
}

class _OutlineRenderBox extends RenderProxyBox {
  _OutlineRenderBox(this._options);

  DebugWidget _options;

  set options(DebugWidget value) {
    final old = _options;
    _options = value;
    if (old.enabled != value.enabled ||
        old.maxDepth != value.maxDepth ||
        old.showSize != value.showSize ||
        old.color != value.color ||
        old.strokeWidth != value.strokeWidth) {
      markNeedsPaint();
    }
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    super.paint(context, offset);
    final root = child;
    if (!_options.enabled || root == null || size.isEmpty) return;

    final canvas = context.canvas;
    final pen = Paint()
      ..color = _options.color
      ..style = PaintingStyle.stroke
      ..strokeWidth = _options.strokeWidth;

    canvas.save();
    canvas.translate(offset.dx, offset.dy);
    canvas.clipRect(Offset.zero & size);
    _outline(canvas, root, pen, 0);
    if (_options.showSize) _drawSize(canvas);
    canvas.restore();
  }

  void _outline(Canvas canvas, RenderObject node, Paint pen, int depth) {
    if (node is RenderBox && node.hasSize && !node.size.isEmpty) {
      final transform = node.getTransformTo(this);
      if (transform.storage.every((v) => v.isFinite) &&
          transform.determinant() != 0) {
        canvas.save();
        canvas.transform(transform.storage);
        final rect = Offset.zero & node.size;
        final inset = pen.strokeWidth / 2;
        if (rect.shortestSide > pen.strokeWidth) {
          canvas.drawRect(rect.deflate(inset), pen);
        } else {
          canvas.drawRect(rect, Paint()..color = pen.color);
        }
        canvas.restore();
      }
    }

    final limit = _options.maxDepth;
    if (limit != null && depth >= limit) return;
    node.visitChildren((child) {
      if (node.paintsChild(child)) {
        _outline(canvas, child, pen, depth + 1);
      }
    });
  }

  void _drawSize(Canvas canvas) {
    final color = _options.color;
    final label = TextPainter(
      text: TextSpan(
        text:
            '${size.width.toStringAsFixed(1)} × ${size.height.toStringAsFixed(1)}',
        style: TextStyle(
          fontSize: 11,
          color: color.computeLuminance() > 0.18
              ? const Color(0xFF000000)
              : const Color(0xFFFFFFFF),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final badge = Size(label.width + 8, label.height + 4);
    if (badge.width <= size.width && badge.height <= size.height) {
      canvas.drawRect(Offset.zero & badge, Paint()..color = color);
      label.paint(canvas, const Offset(4, 2));
    }
    label.dispose();
  }
}
