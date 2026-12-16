import 'package:debug_widget_outline/debug_widget_outline.dart';
import 'package:material_ui/material_ui.dart';

void main() => runApp(const LayoutLab());

/// A live comparison of outer bounds and nested render boxes.
class LayoutLab extends StatelessWidget {
  /// Creates the interactive example.
  const LayoutLab({super.key});

  @override
  Widget build(BuildContext context) {
    ThemeData theme(Brightness brightness) => ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF245E54),
        brightness: brightness,
      ),
      useMaterial3: true,
    );
    return MaterialApp(
      title: 'Layout lab',
      debugShowCheckedModeBanner: false,
      theme: theme(Brightness.light),
      darkTheme: theme(Brightness.dark),
      home: const _LabScreen(),
    );
  }
}

class _LabScreen extends StatefulWidget {
  const _LabScreen();

  @override
  State<_LabScreen> createState() => _LabScreenState();
}

class _LabScreenState extends State<_LabScreen> {
  bool enabled = true;
  bool showSize = true;
  int? depth = 1;
  double stroke = 2;
  double padding = 24;
  int taps = 0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                Text('Layout lab', style: theme.textTheme.headlineLarge),
                const SizedBox(height: 8),
                const Text(
                  'Change the padding and watch the space between the outlines. Run in debug mode to see them.',
                ),
                const SizedBox(height: 24),
                DecoratedBox(
                  decoration: BoxDecoration(color: colors.surfaceContainer),
                  child: DebugWidget(
                    enabled: enabled,
                    showSize: showSize,
                    maxDepth: depth,
                    strokeWidth: stroke,
                    color: colors.brightness == Brightness.dark
                        ? const Color(0xFFFFAB73)
                        : const Color(0xFFBD4314),
                    child: Padding(
                      padding: EdgeInsets.all(padding),
                      child: FilledButton(
                        onPressed: () => setState(() => taps++),
                        child: Text('Taps · $taps'),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Show outlines'),
                  value: enabled,
                  onChanged: (value) => setState(() => enabled = value),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Show size'),
                  value: showSize,
                  onChanged: enabled
                      ? (value) => setState(() => showSize = value)
                      : null,
                ),
                const Divider(),
                const SizedBox(height: 12),
                Text('Render depth', style: theme.textTheme.titleMedium),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final option in const {
                      0: 'Root',
                      1: 'One level',
                      null: 'All',
                    }.entries)
                      ChoiceChip(
                        label: Text(option.value),
                        selected: depth == option.key,
                        onSelected: enabled
                            ? (_) => setState(() => depth = option.key)
                            : null,
                      ),
                  ],
                ),
                const SizedBox(height: 20),
                Text('Stroke · ${stroke.toInt()} px'),
                Slider(
                  min: 1,
                  max: 5,
                  divisions: 4,
                  value: stroke,
                  onChanged: enabled
                      ? (value) => setState(() => stroke = value)
                      : null,
                ),
                Text('Padding · ${padding.toInt()} px'),
                Slider(
                  min: 8,
                  max: 40,
                  divisions: 8,
                  value: padding,
                  onChanged: (value) => setState(() => padding = value),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
