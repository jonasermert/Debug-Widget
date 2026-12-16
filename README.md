# DebugWidget · Flutter layout inspection

**[Two-minute demo](#two-minute-demo) · [Setup](#setup) · [How it works](#how-it-works) · [Manual checks](#manual-checks)**

Where does the extra space around a label come from? Wrap the padding in a red outline and the text in a blue one. The gap between them shows exactly how much room the padding takes.

<details open>
<summary><strong>Contents</strong></summary>

1. **Explore** · [Tech stack](#tech-stack) · [FAQ](#faq)
2. **Try it** · [Setup](#setup) · [Two-minute demo](#two-minute-demo)
3. **Understand the implementation** · [Parameters](#parameters) · [How it works](#how-it-works)
4. **Verify** · [Manual checks](#manual-checks) · [Troubleshooting](#troubleshooting)

</details>

## Tech stack

| Layer | Role |
| --- | --- |
| Dart 3.6.1 or later in the 3.x series | Language range declared in the manifest |
| Flutter widgets | `DebugWidget` wraps one child |
| Flutter rendering | A `RenderProxyBox` paints one rectangle after its child |

## FAQ

**Does a single wrapper outline every descendant?** Each instance paints its own bounds. Add another instance for each box you want to compare.

**Can I run this checkout directly?** The [source file](lib/main.dart) defines a widget and has no application entry point. Use it in an existing Flutter app or follow the steps below.

**Will the outlines appear in a release build?** Yes. Remove the wrappers before shipping this version.

## Setup

From the repository root, create a separate example app and copy the helper into it.

```sh
flutter create ../outline_demo
cp lib/main.dart ../outline_demo/lib/debug_widget.dart
cd ../outline_demo
```

## Two-minute demo

Replace the example app's `lib/main.dart` with this code and run `flutter run` from the example directory.

```dart
import 'package:flutter/material.dart';
import 'debug_widget.dart';

void main() {
  runApp(
    const MaterialApp(
      home: Scaffold(
        body: Center(
          child: DebugWidget(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: DebugWidget(
                color: Colors.blue,
                child: Text('Delivery address'),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
```

Change `16` to `32` and hot reload. The red rectangle grows by 32 logical pixels along each axis. The blue rectangle still fits the label.

## Parameters

| Input | Default | Effect |
| --- | --- | --- |
| `child` | Required | Supplies the content and determines the wrapper's size under the parent constraints |
| `color` | `Colors.red` | Sets the stroke color for this wrapper |

## How it works

```mermaid
flowchart TD
  A[DebugWidget] --> B[SingleChildRenderObjectWidget]
  B --> C[RenderProxyBox]
  C --> D[Paint child]
  D --> E[Stroke the wrapper bounds]
```

The render object uses `offset & size` to compute the rectangle. Its one-pixel stroke is centered on the edge. It adds no padding, so a clipping ancestor can hide part of that stroke.

## Manual checks

| Action | Expected result |
| --- | --- |
| Run the demo | One red outer edge and one blue inner edge |
| Remove the inner wrapper, keeping the text | Only the red edge remains |
| Replace both wrappers with their children | The label keeps its position |

## Troubleshooting

- **Missing entry point** — Run the app created in [Setup](#setup).
- **Two outlines look like one** — Check whether both wrappers have the same size and offset.
- **A color change appears late** — This version updates the color field without explicitly scheduling a repaint. A full restart redraws the example.
