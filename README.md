# Debug Widget Outline

[![pub package](https://img.shields.io/pub/v/debug_widget_outline.svg)](https://pub.dev/packages/debug_widget_outline)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

![Debug Widget Outline · See the boxes behind your layout.](docs/images/banner.svg)

**Debug Widget Outline** draws the edges of the boxes in one part of your app. Wrap a widget in `DebugWidget` to answer three questions. Where does the extra space come from? How wide is this child really? Which box is larger than it looks?

- **Only where you need it.** Outline a single box, a few levels or everything below it. The rest of the app stays as it is.
- **Nothing moves.** The lines are drawn on top. They add no padding, and taps still reach your widget.
- **Sizes at a glance.** A badge shows width and height in logical pixels.
- **Gone in release.** Profile and release builds contain your widget without outlines.

It has no dependencies besides Flutter and runs on Android, iOS, web, Windows, macOS and Linux.

<img src="docs/images/layout-lab.gif" width="420" alt="Animation: in the Layout lab, the padding of a button grows, the outlines switch between root, all and one level, and the button is tapped while outlined.">

*The [example app](example/lib/main.dart). The gap between the two outlines is the padding.*

## Table of contents

<details open>
<summary><strong>Chapter overview</strong></summary>

1. **Get started**
   - [Quick start](#quick-start)
   - [Installation](#installation)
   - [Run the demo](#run-the-demo)

2. **Inspect a layout**
   - [Choose the depth](#choose-the-depth)
   - [Compare two boxes](#compare-two-boxes)
   - [Show the size](#show-the-size)
   - [Switch the outlines on and off](#switch-the-outlines-on-and-off)
   - [All options](#all-options)

3. **Understand the package**
   - [Which tool to use](#which-tool-to-use)
   - [How it works](#how-it-works)
   - [Known limits](#known-limits)
   - [FAQ](#faq)
   - [Troubleshooting](#troubleshooting)

4. **Follow the project**
   - [Development and tests](#development-and-tests)
   - [Migration](#migration)
   - [Changelog](CHANGELOG.md)
   - [License](#license)

</details>

## Quick start

1. Add the package:

   ```sh
   flutter pub add debug_widget_outline
   ```

2. Wrap the widget you want to inspect:

   ```dart
   import 'package:debug_widget_outline/debug_widget_outline.dart';
   import 'package:flutter/widgets.dart';

   class Address extends StatelessWidget {
     const Address({super.key});

     @override
     Widget build(BuildContext context) => const DebugWidget(
       maxDepth: 1,
       child: Padding(
         padding: EdgeInsets.all(16),
         child: Text('Delivery address'),
       ),
     );
   }
   ```

3. Place `Address` inside a `Center` on a page of your app and run it in debug mode.

You see two red outlines. The outer one is the padding, the inner one is the text. Change the padding, and the gap between them changes with it.

## Installation

| Requirement | Version |
| --- | --- |
| Flutter | 3.32 or later |
| Dart | 3.8 or later |

`flutter pub add` writes the dependency for you. To add it by hand, edit `pubspec.yaml`:

```yaml
dependencies:
  debug_widget_outline: ^0.1.0
```

### Run the demo

**Layout lab** lets you change the padding, depth, stroke and size badge of a live preview. It needs Flutter 3.47 or later.

```sh
git clone https://github.com/jonasermert/Debug-Widget.git
cd Debug-Widget/example
flutter run -d chrome
```

It also runs on Android and iOS. `flutter devices` lists the IDs you can use instead of `chrome`.

| Try this | What to look for |
| --- | --- |
| Drag **Padding** from 24 to 40 | The gap grows by 16 logical pixels on each side |
| Select **Root**, then **All** | First only the outer frame, then also the boxes inside the button |
| Tap the button, then turn off **Show outlines** | The button works, and the counter keeps its value |

## Choose the depth

![Three times the same delivery card. With maxDepth 0 only the card is outlined, with 2 also the row, the icon and the text column, with null every single text too.](docs/images/depth.png)

`maxDepth` sets how many levels below the wrapped widget are outlined.

```dart
const DebugWidget(
  maxDepth: 2,
  child: DeliveryCard(),
)
```

| Value | Outlines |
| --- | --- |
| `0` | Only the wrapped widget. This is the default. |
| `1`, `2`, … | That many levels of boxes below it as well |
| `null` | Everything below it |

A level is a render box, not a widget. One widget can create several boxes or none, so try the next value if a box you expect is missing.

## Compare two boxes

![Left: a green outline around the padding and a yellow one around the text Order total. Right: a row in which the expanded price is outlined and shows its size.](docs/images/compare.png)

To see just the two edges that matter, nest two wrappers with different colors. You do not have to count levels.

```dart
const DebugWidget(
  color: Color(0xFF75DFB4),
  child: Padding(
    padding: EdgeInsets.symmetric(horizontal: 40, vertical: 16),
    child: DebugWidget(
      color: Color(0xFFF5C451),
      child: Text('Order total'),
    ),
  ),
)
```

## Show the size

`showSize` adds a badge with the width and height of the wrapped widget. This tells you, for example, how much space an `Expanded` receives:

```dart
const Row(
  children: [
    SizedBox(width: 80, child: Text('Total')),
    Expanded(
      child: DebugWidget(
        showSize: true,
        child: SizedBox(height: 64, child: Center(child: Text('€24.00'))),
      ),
    ),
  ],
)
```

> **Keep `Expanded`, `Flexible` and `Positioned` outside.** They must be direct children of their `Row`, `Column` or `Stack`. Put `DebugWidget` inside them.

The badge appears only if it fits into the widget.

## Switch the outlines on and off

Leave the wrapper in place and control it with `enabled`, for example from a debug menu. The state of your widget is kept.

```dart
DebugWidget(
  enabled: showOutlines,
  child: const DeliveryCard(),
)
```

## All options

| Option | Default | Meaning |
| --- | --- | --- |
| `child` | required | The widget to inspect |
| `enabled` | `true` | Whether outlines are drawn in debug builds |
| `color` | `Color(0xFFF44336)`, red | Color of the outlines and the badge |
| `strokeWidth` | `1` | Line width in logical pixels, greater than zero |
| `maxDepth` | `0` | [Levels](#choose-the-depth) below the wrapped widget, `null` for all |
| `showSize` | `false` | Whether the [size badge](#show-the-size) is shown |

## Which tool to use

| You want to | Use |
| --- | --- |
| Watch the boxes of one part while you work on it | `DebugWidget` |
| See the boxes of the whole app at once | Flutter's `debugPaintSizeEnabled` |
| Select a widget and explore the tree and its constraints | The Flutter Inspector in DevTools |

## How it works

1. `DebugWidget` lays out and paints your widget as usual.
2. It then walks through the boxes below it, up to `maxDepth`, and draws the inner edge of each one. Rotated and scaled boxes are outlined as they appear on screen.
3. The badge is drawn last. Everything is clipped to the bounds of the wrapped widget.

Changing an option only repaints. The layout is not calculated again.

In profile and release builds, `DebugWidget` returns your widget directly.

## Known limits

- With `maxDepth: null`, large parts of an app contain many boxes to visit. Start with a small part.
- Outlines ignore inner clips, rounded corners and overlapping siblings. They can show edges you cannot see otherwise.
- Areas that repaint on their own, such as scrolling lists or animations, can move away from their outlines. Place `DebugWidget` inside the moving part.
- Slivers cannot be wrapped directly. Wrap a box inside the sliver instead, such as a list item.

## FAQ

**Will my users see the outlines?** No. They appear only in debug builds.

**Do I have to remove `DebugWidget` before a release?** No, but it is good practice once you have found the problem.

**Does it change my layout?** No. The lines are drawn inside the edges of each box and take up no space.

**Does it turn on Flutter's debug painting?** No. Only the part you wrap is outlined.

**Why do I see fewer lines than widgets?** Some widgets have no box of their own, and boxes of the same size share one line.

## Troubleshooting

| Problem | Solution |
| --- | --- |
| No outline | Run a debug build. Check that `enabled` is `true` and that the widget has a size. |
| Only one line | Increase `maxDepth`. The boxes may also have the same size. |
| The size badge is missing | The widget is too small for it. Make it larger while you inspect it. |
| "Incorrect use of ParentDataWidget" | Move `DebugWidget` inside `Expanded`, `Flexible` or `Positioned`. |
| Outlines lag behind while scrolling | Wrap a list item instead of the list. |

## Development and tests

Problems and ideas are welcome in the [issues](https://github.com/jonasermert/Debug-Widget/issues). Run these commands from the repository root, with a Flutter version that can run the [demo](#run-the-demo):

```sh
flutter pub get
dart format --output=none --set-exit-if-changed lib test example/lib example/test
flutter analyze
flutter test
(cd example && flutter test)
```

| Area | What the tests check |
| --- | --- |
| [Outlines](test/debug_widget_test.dart) | Position, color, depth and width of the lines, size badge |
| [Transformed and hidden boxes](test/debug_widget_test.dart) | Correct positions, no lines for hidden widgets |
| [Behavior](test/debug_widget_test.dart) | State, taps and screen reader labels, tiny and empty boxes |
| [Layout lab](example/test/layout_lab_test.dart) | Controls of the demo, preserved counter |

The images above show the real widget. [`render_images.dart`](example/tool/render_images.dart) creates them.

## Migration

If you copied `DebugWidget` into your project before it became a package, delete the copy and import `package:debug_widget_outline/debug_widget_outline.dart`. `DebugWidget(child: …)` and `color` work as before.

## License

[MIT](LICENSE)
