import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Screen-width breakpoints used across the app.
class Breakpoints {
  /// Below this the app uses the phone layout (bottom navigation bar).
  static const double tablet = 700;

  /// From this width the app shows a side menu and multi-column layouts.
  static const double desktop = 1000;

  /// From this width the side menu shows labels next to the icons.
  static const double wideDesktop = 1250;

  /// Maximum width of the whole app on very large monitors.
  static const double maxContent = 1440;
}

bool isTabletOrWider(BuildContext context) =>
    MediaQuery.sizeOf(context).width >= Breakpoints.tablet;

bool isDesktop(BuildContext context) =>
    MediaQuery.sizeOf(context).width >= Breakpoints.desktop;

/// Width for the content of an [AlertDialog]: [ideal] on big screens,
/// shrinking on small phones so the dialog never overflows.
double dialogWidth(BuildContext context, double ideal) {
  // AlertDialog adds roughly 128px of horizontal insets and padding.
  final available = MediaQuery.sizeOf(context).width - 128;
  return math.max(200, math.min(ideal, available));
}

/// Turned on once the user is inside the app (after login). While on, the app
/// is centred and limited to [Breakpoints.maxContent] on very wide screens.
final ValueNotifier<bool> appFrameEnabled = ValueNotifier<bool>(false);

/// Wraps the whole app. The widget structure stays the same whether the frame
/// is on or off, so the Navigator keeps its state when it is toggled.
class AppFrame extends StatelessWidget {
  final Widget child;

  const AppFrame({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: appFrameEnabled,
      builder: (context, enabled, _) {
        return ColoredBox(
          color: const Color(0xFFE6EBF1),
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: enabled ? Breakpoints.maxContent : double.infinity,
              ),
              child: child,
            ),
          ),
        );
      },
    );
  }
}

/// Lays [children] out in 1, 2 or 3 columns depending on the available width,
/// so lists use the space on wide screens. Items keep their own height and are
/// dealt out left-to-right, row by row. On phones it is a plain single column.
class ColumnsLayout extends StatelessWidget {
  final List<Widget> children;

  /// Narrowest a column may get before the layout drops to fewer columns.
  final double minColumnWidth;

  final int maxColumns;
  final double spacing;

  const ColumnsLayout({
    super.key,
    required this.children,
    this.minColumnWidth = 420,
    this.maxColumns = 3,
    this.spacing = 16,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = ((constraints.maxWidth + spacing) /
                (minColumnWidth + spacing))
            .floor()
            .clamp(1, maxColumns);

        if (columns == 1 || children.length < 2) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: children,
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var c = 0; c < columns; c++) ...[
              if (c > 0) SizedBox(width: spacing),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = c; i < children.length; i += columns)
                      children[i],
                  ],
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}
