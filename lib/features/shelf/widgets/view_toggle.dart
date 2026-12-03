import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/theme/app_theme.dart';
import '../../../l10n/l10n.dart';

/// How the Reciters tab shows the catalog.
enum ShelfViewMode { shelf, list }

/// Shelf ⇄ list switch at the top of the Reciters tab.
/// Icon-only to stay compact; each segment has a tooltip for screen readers.
class ViewToggle extends StatelessWidget {
  const ViewToggle({super.key, required this.mode, required this.onChanged});

  final ShelfViewMode mode;
  final ValueChanged<ShelfViewMode> onChanged;

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<ShelfViewMode>(
      segments: [
        ButtonSegment(
          value: ShelfViewMode.shelf,
          icon: Icon(Icons.shelves, size: 18.r),
          tooltip: context.l10n.viewShelf,
        ),
        ButtonSegment(
          value: ShelfViewMode.list,
          icon: Icon(Icons.view_list, size: 18.r),
          tooltip: context.l10n.viewList,
        ),
      ],
      selected: {mode},
      onSelectionChanged: (s) => onChanged(s.first),
      showSelectedIcon: false,
      style: SegmentedButton.styleFrom(
        visualDensity: VisualDensity.compact,
        selectedBackgroundColor: Theme.of(context).colorScheme.primary,
        selectedForegroundColor: Theme.of(context).colorScheme.onPrimary,
        foregroundColor: Theme.of(context).colorScheme.primary,
        side: const BorderSide(color: AppColors.stroke),
      ),
    );
  }
}
