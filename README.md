# DebugWidget · Flutter layout inspection

**[Two-minute demo](#two-minute-demo) · [Installation](#installation) · [API](#api) · [Tests](#tests)**

Why is a button wider than its label? Wrap the padded button in `DebugWidget` and set `maxDepth: 1`. The outer line marks the space allocated to the padding. The inner line shows where the button starts. Change the padding and watch the gap move.

```dart
import 'package:debug_widget_outline/debug_widget_outline.dart';
import 'package:flutter/widgets.dart';

const address = DebugWidget(
  maxDepth: 1,
  strokeWidth: 2,
  child: Padding(
    padding: EdgeInsets.all(16),
    child: Text('Delivery address'),
  ),
);
```

Place `address` inside a `Center` in an existing Flutter screen. The default red strokes sit inside the boxes. They add no padding, and taps still reach the child.

<details open>
<summary><strong>Contents</strong></summary>

1. **Explore** · [Two-minute demo](#two-minute-demo) · [FAQ](#faq)
2. **Integrate** · [Installation](#installation) · [API](#api) · [Practical examples](#practical-examples)
3. **Understand** · [Tech stack](#tech-stack) · [Rendering flow](#rendering-flow) · [Limits](#limits)
4. **Verify** · [Tests](#tests) · [Troubleshooting](#troubleshooting) · [License](#license)

</details>

## Two-minute demo

From a source checkout, start the example in debug mode.

```sh
flutter pub get
cd example
flutter run -d chrome
```

| Try this in Layout lab | What to look for |
| --- | --- |
| Select **Root** | One frame around the preview |
| Select **One level** | Another frame around the button's outer box |
| Drag **Padding** from 24 to 40 | The gap grows by 16 logical pixels on each side |
| Select **All** | Internal button boxes become visible. Several can overlap |
| Tap the button twice, then turn off **Show outlines** | The counter stays at two and the button remains interactive |
| Turn the outlines back on and toggle **Show size** | The small badge reports the outer width and height |

The checkout also includes Android and iOS runners. Use `flutter devices` and replace `chrome` with a device ID. The published archive omits native runner files to keep it small.

## FAQ

**Will customers see the overlay?** In profile and release builds, the widget returns its child directly. In debug builds, `enabled: false` keeps the child's state in place while switching off the extra painting.

**Does this turn on Flutter's global debug paint?** No. Only the subtree you wrap is inspected.

**Does each line correspond to a widget?** A line represents a render box. A widget may build several boxes or none of its own. Two boxes with the same bounds can look like a single line.

## Installation

For a local checkout, put the package and your application in adjacent directories and add the path to your app's `pubspec.yaml`. Adjust the directory name to match your checkout.

```yaml
dependencies:
  flutter:
    sdk: flutter
  debug_widget_outline:
    path: ../Debug-Widget
```

Run `flutter pub get`. Once the package is available on pub.dev, use `flutter pub add debug_widget_outline` for the hosted dependency.

**Migrating from the original helper** — Replace the local file import with `package:debug_widget_outline/debug_widget_outline.dart`. Existing `DebugWidget(child: ...)` and `color` arguments still work. Remove the copied class to avoid conflicting imports.

## API

| Argument | Default | Behavior |
| --- | --- | --- |
| `child` | Required | Flutter widget with a box at its root |
| `enabled` | `true` | Controls the overlay in debug mode |
| `color` | `Color(0xFFF44336)` | Outline and badge background |
| `strokeWidth` | `1.0` | Positive, finite width in logical pixels |
| `maxDepth` | `0` | Zero marks the root. Positive values add render levels. `null` visits the full subtree |
| `showSize` | `false` | Shows the root dimensions to one decimal place if the badge fits |

## Practical examples

### Compare two specific boxes

To see just the two edges that matter, assign different colors to nested wrappers. This also works when several intermediate render objects make the depth difficult to predict.

```dart
const comparison = DebugWidget(
  color: Color(0xFF1565C0),
  child: Padding(
    padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
    child: DebugWidget(
      color: Color(0xFFE65100),
      child: Text('Order total'),
    ),
  ),
);
```

### Inspect a flexible child

Keep `Expanded` directly under its `Row`. The wrapper inside it sees the width remaining after the fixed portion is laid out.

```dart
const row = Row(
  children: [
    SizedBox(width: 80, child: Text('Total')),
    Expanded(
      child: DebugWidget(
        showSize: true,
        child: SizedBox(height: 48, child: Center(child: Text('€24.00'))),
      ),
    ),
  ],
);
```

## Tech stack

| Component | Purpose |
| --- | --- |
| Flutter ≥3.32 and Dart ≥3.8 within 3.x | Library SDK constraints. Flutter is the only runtime dependency |
| Flutter ≥3.47 and Dart ≥3.13 within 3.x | Example app with Material 3 and `material_ui` |
| `lib/debug_widget_outline.dart` | Public entry point exporting `DebugWidget` |
| `lib/src/debug_widget.dart` | Render proxy, traversal, outline painting and size text |
| `flutter_test` | Pixel checks and interactive widget tests |

## Rendering flow

```mermaid
flowchart TD
  A[Build DebugWidget] --> B{Debug mode?}
  B -->|No| C[Return child directly]
  B -->|Yes| D[Lay out and paint child]
  D --> E{Enabled and nonempty?}
  E -->|No| F[Finish]
  E -->|Yes| G[Draw root and selected descendants]
  G --> H{Size requested and fits?}
  H -->|Yes| I[Paint size badge]
  H -->|No| F
```

The proxy paints its child first. It transforms each eligible box into the wrapper's coordinate space and clips the overlay to the outer bounds. Changing an inspection option requests a repaint. The existing child keeps its position and state.

## Limits

- Start with a small subtree. Unlimited depth visits many render objects and computes a transform for each box.
- The overlay shows layout geometry. Inner clips, rounded corners and overlapping siblings can hide parts of the underlying content while the outlines remain visible.
- An independently repainting layer can change between wrapper paints. For scrolling or animations, place the inspector inside the changing region.
- The root must be a box. For slivers, wrap a box inside the sliver, such as a list item.

## Tests

From the repository root, use a Flutter SDK that meets the example requirements.

```sh
flutter pub get
dart format --output=none --set-exit-if-changed lib test example/lib example/test
flutter analyze
flutter test
(cd example && flutter test)
dart pub publish --dry-run
```

| Coverage | Regression detected |
| --- | --- |
| Pixel sampling | Wrong stroke position, color, depth, width or badge visibility |
| Transforms and offstage children | Misplaced lines or outlines from hidden descendants |
| State and semantics | Lost state, blocked taps or missing accessibility labels |
| Empty and tiny boxes | Paint failures at small dimensions |
| Example interaction | Incorrect controls or a reset counter |

## Troubleshooting

| Symptom | Check |
| --- | --- |
| No outline | Use a debug build and check `enabled` and the child's size |
| Only one line | Increase `maxDepth` or compare two differently sized boxes |
| Missing size label | Give the root more space. The badge is skipped when it would overflow |
| Parent data error | Move the wrapper inside `Expanded`, `Flexible` or `Positioned` |
| Missing application entry point | Run `flutter run` from the `example` directory |

## License

MIT © 2026 Jonas Ermert. See the included LICENSE file.
