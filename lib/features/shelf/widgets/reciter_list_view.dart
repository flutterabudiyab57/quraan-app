import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_tokens.dart';
import '../../catalog/domain/reciter.dart';
import '../../catalog/domain/reciter_search.dart';
import 'reciter_tile.dart';
import '../../../l10n/l10n.dart';

/// List mode of the Reciters tab: search field + one [ReciterTile] per match.
///
/// A sliver, so it scrolls together with the tab header. The query lives in
/// [controller] (owned by the screen), so it survives switching to the shelf
/// and back. No Cubit: the catalog is a fixed list of 10, and filtering it is
/// pure view state (docs/DESIGN_PLAN.md §5, tab 1).
class ReciterListView extends StatelessWidget {
  const ReciterListView({
    super.key,
    required this.reciters,
    required this.controller,
    required this.onOpen,
    this.playingId,
  });

  final List<Reciter> reciters;
  final TextEditingController controller;
  final ValueChanged<Reciter> onOpen;
  final String? playingId;

  @override
  Widget build(BuildContext context) {
    final hPad = EdgeInsets.symmetric(horizontal: 16.w);
    return SliverMainAxisGroup(
      slivers: [
        SliverPadding(
          padding: hPad,
          sliver:
              SliverToBoxAdapter(child: _SearchField(controller: controller)),
        ),
        SliverToBoxAdapter(child: SizedBox(height: AppGap.l.h)),
        // Rebuilds only the results on each keystroke, not the whole tab.
        ValueListenableBuilder<TextEditingValue>(
          valueListenable: controller,
          builder: (context, value, _) {
            final items = filterReciters(reciters, value.text);
            if (items.isEmpty) {
              return SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.all(32.r),
                  child: Text(
                    context.l10n.noReciterFound,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 14.sp, color: AppColors.muted),
                  ),
                ),
              );
            }
            return SliverPadding(
              padding: hPad,
              sliver: SliverList.separated(
                itemCount: items.length,
                separatorBuilder: (_, __) => SizedBox(height: AppGap.m.h),
                itemBuilder: (_, i) => ReciterTile(
                  reciter: items[i],
                  playing: items[i].id == playingId,
                  onTap: () {
                    FocusScope.of(context).unfocus();
                    onOpen(items[i]);
                  },
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    OutlineInputBorder border(Color c) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.pill),
          borderSide: BorderSide(color: c, width: AppStroke.l),
        );
    return TextField(
      controller: controller,
      textInputAction: TextInputAction.search,
      style: TextStyle(fontSize: 15.sp),
      decoration: InputDecoration(
        hintText: context.l10n.searchReciter,
        hintStyle: TextStyle(fontSize: 15.sp, color: AppColors.muted),
        prefixIcon: const Icon(Icons.search, color: AppColors.muted),
        // Clear button only while there is text.
        suffixIcon: ValueListenableBuilder<TextEditingValue>(
          valueListenable: controller,
          builder: (_, v, __) => v.text.isEmpty
              ? const SizedBox.shrink()
              : IconButton(
                  onPressed: controller.clear,
                  icon: const Icon(Icons.close, color: AppColors.muted),
                  tooltip: context.l10n.clearSearch,
                ),
        ),
        isDense: true,
        contentPadding: EdgeInsets.symmetric(vertical: 12.h),
        enabledBorder: border(AppColors.stroke),
        focusedBorder: border(Theme.of(context).colorScheme.primary),
      ),
    );
  }
}
