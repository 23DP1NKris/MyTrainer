// Spacing that follows the screen: small phones get narrower margins, tablets
// and landscape keep the content in a readable column, and nothing ends up
// under a camera cutout or the system's navigation buttons.
import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Widest column of content.
const maxContentWidth = 600.0;

/// Space between the content and the edge of the screen.
double sideSpace(BuildContext context) {
  final width = MediaQuery.sizeOf(context).width;
  if (width < 360) return 12;
  if (width < 600) return 16;
  return math.max(24, (width - maxContentWidth) / 2);
}

/// Padding of a scrolling page. The bottom adds the system's own space, which
/// a list with its own padding would otherwise ignore.
EdgeInsets pagePadding(BuildContext context, {double top = 4, double bottom = 24}) {
  final side = sideSpace(context);
  final system = MediaQuery.paddingOf(context);
  return EdgeInsets.fromLTRB(math.max(side, system.left + 12), top,
      math.max(side, system.right + 12), bottom + system.bottom);
}

/// Padding of a row above or below the scrolling part.
EdgeInsets rowPadding(BuildContext context, {double top = 0, double bottom = 0}) =>
    pagePadding(context, top: top, bottom: 0).copyWith(bottom: bottom);

/// Padding of a bottom sheet with a form: stays above the keyboard.
EdgeInsets sheetPadding(BuildContext context) =>
    EdgeInsets.fromLTRB(16, 0, 16, 16 + MediaQuery.viewInsetsOf(context).bottom);

/// A row of choices that scrolls sideways out to the edges of the screen, also
/// from inside a page's padding.
class ChoiceRow<T> extends StatelessWidget {
  const ChoiceRow({
    super.key,
    required this.values,
    required this.selected,
    required this.label,
    required this.onSelected,
  });
  final List<T> values;
  final T selected;
  final String Function(T value) label;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final width = MediaQuery.sizeOf(context).width;
    return SizedBox(
      height: math.max(48, MediaQuery.textScalerOf(context).scale(16) + 34),
      child: LayoutBuilder(
        builder: (context, box) {
          final overhang = math.max(0.0, (width - box.maxWidth) / 2);
          final side = overhang > 0 ? overhang : rowPadding(context).left;
          return OverflowBox(
            maxWidth: math.max(width, box.maxWidth),
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: side),
              itemCount: values.length,
              separatorBuilder: (_, _) => const SizedBox(width: 6),
              itemBuilder: (_, i) => ChoiceChip(
                label: Text(label(values[i])),
                labelStyle: TextStyle(
                    color: values[i] == selected ? scheme.surface : scheme.onSurface),
                selected: values[i] == selected,
                onSelected: (_) => onSelected(values[i]),
              ),
            ),
          );
        },
      ),
    );
  }
}
