import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/theme/app_theme.dart';
import '../../catalog/domain/reciter.dart';
import 'reciter_portrait.dart';

/// "قائمة القراء" (Figma 36:653) as a full-height sheet: title, search,
/// close button, and a card per reciter with a play button.
/// Desktop shows 2 columns; on a phone it's one column.
///
/// Returns nothing; the caller acts through [onPlay] / [onSelect].
Future<void> showReciterListSheet(
  BuildContext context, {
  required List<Reciter> reciters,
  required String? currentId,
  required ValueChanged<Reciter> onPlay,
}) {
  return showModalBottomSheet<void>(
    context: context,
    // Above the shell's mini player, not inside the nested navigator.
    useRootNavigator: true,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => FractionallySizedBox(
      heightFactor: 0.9,
      child: _ReciterListSheet(
        reciters: reciters,
        currentId: currentId,
        onPlay: onPlay,
      ),
    ),
  );
}

class _ReciterListSheet extends StatefulWidget {
  const _ReciterListSheet({
    required this.reciters,
    required this.currentId,
    required this.onPlay,
  });

  final List<Reciter> reciters;
  final String? currentId;
  final ValueChanged<Reciter> onPlay;

  @override
  State<_ReciterListSheet> createState() => _ReciterListSheetState();
}

class _ReciterListSheetState extends State<_ReciterListSheet> {
  String _query = '';

  /// Search ignores spaces and alef/ya variants, so "عبد الباسط" finds
  /// "عبدالباسط" and "ابو" finds "أبو".
  static String _norm(String s) => s
      .replaceAll(RegExp('[أإآ]'), 'ا')
      .replaceAll('ى', 'ي')
      .replaceAll('ة', 'ه')
      .replaceAll(' ', '');

  @override
  Widget build(BuildContext context) {
    final q = _norm(_query.trim());
    final items = q.isEmpty
        ? widget.reciters
        : widget.reciters.where((r) => _norm(r.name).contains(q)).toList();

    return Container(
      decoration: BoxDecoration(
        color: RadioColors.sheetBg,
        borderRadius: BorderRadius.vertical(top: Radius.circular(27.r)),
        border: Border.all(color: RadioColors.arrow, width: 2.7),
      ),
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 8.h),
              child: Row(
                children: [
                  Text('قائمة القراء',
                      style: TextStyle(color: Colors.white, fontSize: 24.sp)),
                  const Spacer(),
                  _CloseButton(onTap: () => Navigator.pop(context)),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: TextField(
                onChanged: (v) => setState(() => _query = v),
                style: TextStyle(color: Colors.white, fontSize: 15.sp),
                cursorColor: RadioColors.arrow,
                decoration: InputDecoration(
                  hintText: 'ابحث عن قارئ',
                  hintStyle: TextStyle(
                      color: RadioColors.labelWarm.withValues(alpha: 0.6),
                      fontSize: 15.sp),
                  prefixIcon: const Icon(Icons.search, color: RadioColors.labelWarm),
                  filled: true,
                  fillColor: RadioColors.labelWarm.withValues(alpha: 0.05),
                  contentPadding: EdgeInsets.symmetric(vertical: 12.h),
                  enabledBorder: _border(0.5),
                  focusedBorder: _border(0.9),
                ),
              ),
            ),
            SizedBox(height: 12.h),
            Expanded(
              child: items.isEmpty
                  ? Center(
                      child: Text('مفيش قارئ بالاسم ده',
                          style: TextStyle(
                              color: RadioColors.labelWarm, fontSize: 14.sp)),
                    )
                  : ListView.separated(
                      padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 16.h),
                      itemCount: items.length,
                      separatorBuilder: (_, __) => SizedBox(height: 12.h),
                      itemBuilder: (_, i) => _ReciterCard(
                        reciter: items[i],
                        current: items[i].id == widget.currentId,
                        onPlay: () {
                          Navigator.pop(context);
                          widget.onPlay(items[i]);
                        },
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  OutlineInputBorder _border(double a) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(39.r),
        borderSide: BorderSide(
          color: RadioColors.labelWarm.withValues(alpha: a),
          width: 2,
        ),
      );
}

class _ReciterCard extends StatelessWidget {
  const _ReciterCard({
    required this.reciter,
    required this.current,
    required this.onPlay,
  });

  final Reciter reciter;
  final bool current;
  final VoidCallback onPlay;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: RadioColors.dotIdle.withValues(alpha: 0.15),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(21.r),
        side: BorderSide(
          color: current ? RadioColors.arrow : RadioColors.dotIdle,
          width: 1.6,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPlay,
        child: SizedBox(
          height: 84.h,
          child: Row(
            children: [
              Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12.w),
                  child: Text(
                    reciter.name,
                    maxLines: 2,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              Container(
                width: 46.r,
                height: 46.r,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: RadioColors.arrow.withValues(alpha: 0.05),
                  border: Border.all(color: RadioColors.dotIdle, width: 1.6),
                ),
                child: Icon(Icons.play_arrow,
                    color: const Color(0xFFFFE4BB),
                    size: 24.r,
                    semanticLabel: 'تشغيل ${reciter.name}'),
              ),
              SizedBox(width: 12.w),
              // RTL: the photo ends up on the left edge, as in Figma.
              SizedBox(
                width: 100.w,
                child: ReciterPortrait(reciter: reciter),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CloseButton extends StatelessWidget {
  const _CloseButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: RadioColors.labelWarm.withValues(alpha: 0.15),
      shape: CircleBorder(
        side: BorderSide(color: RadioColors.labelWarm.withValues(alpha: 0.6), width: 2.1),
      ),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Padding(
          padding: EdgeInsets.all(10.r),
          child: Icon(Icons.close,
              color: RadioColors.labelWarm, size: 20.r, semanticLabel: 'إغلاق'),
        ),
      ),
    );
  }
}
