import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/theme/app_theme.dart';
import '../../catalog/domain/reciter.dart';
import '../../catalog/widgets/reciter_portrait.dart';
import '../../../l10n/l10n.dart';

/// The glass dial window: reciter cards on a PageView over a frequency
/// scale, with a fixed needle in the middle.
///
/// The radio reads left → right like the Figma (and like the key row), so
/// the dial is forced to LTR: next station is to the right.
class StationDial extends StatefulWidget {
  const StationDial({
    super.key,
    required this.stations,
    required this.index,
    required this.onChanged,
    this.errorText,
    this.onRetry,
  });

  final List<Reciter> stations;
  final int index;
  final ValueChanged<int> onChanged;
  /// Localized message; non-null shows the retry overlay.
  final String? errorText;
  final VoidCallback? onRetry;

  @override
  State<StationDial> createState() => _StationDialState();
}

class _StationDialState extends State<StationDial> {
  late final PageController _controller =
      PageController(initialPage: widget.index, viewportFraction: 0.4);

  /// True while the dial animates to an index set from outside. PageView
  /// fires onPageChanged for every page it passes (0 -> 3 reports 1, 2, 3);
  /// forwarding those would make RadioCubit re-select stations the user
  /// never picked and, while live, reload the stream that is already on.
  bool _followingOutside = false;

  @override
  void didUpdateWidget(covariant StationDial old) {
    super.didUpdateWidget(old);
    // Index changed from outside (knob, buttons, list, lock screen):
    // animate the dial to it. A user swipe already sits on that page.
    if (_controller.hasClients &&
        (_controller.page ?? widget.index).round() != widget.index) {
      _followingOutside = true;
      _controller
          .animateToPage(
            widget.index,
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeOutCubic,
          )
          .whenComplete(() => _followingOutside = false);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 190.h,
      decoration: BoxDecoration(
        color: RadioColors.glass,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: RadioColors.brassDark, width: 2),
      ),
      clipBehavior: Clip.antiAlias,
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Stack(
          children: [
            Positioned.fill(
              bottom: 34.h,
              left: 22.w,
              right: 22.w,
              child: PageView.builder(
                controller: _controller,
                itemCount: widget.stations.length,
                onPageChanged: (i) {
                  if (!_followingOutside) widget.onChanged(i);
                },
                itemBuilder: (context, i) => _StationCard(
                  controller: _controller,
                  index: i,
                  reciter: widget.stations[i],
                  onTap: () => widget.onChanged(i),
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: 34.h,
              child: const CustomPaint(painter: _FrequencyScalePainter()),
            ),
            // ‹ › arrows (Figma 26:563 "القارئ السابق" left, 26:576 "القارئ
            // التالي" right).
            Positioned(
              right: 0,
              top: 0,
              bottom: 34.h,
              child: _DialArrow(
                glyph: '›',
                label: context.l10n.nextReciter,
                onTap: () => widget
                    .onChanged((widget.index + 1) % widget.stations.length),
              ),
            ),
            Positioned(
              left: 0,
              top: 0,
              bottom: 34.h,
              child: _DialArrow(
                glyph: '‹',
                label: context.l10n.previousReciter,
                onTap: () => widget.onChanged(
                    (widget.index - 1 + widget.stations.length) %
                        widget.stations.length),
              ),
            ),
            // Needle
            Align(
              alignment: Alignment.bottomCenter,
              child:
                  Container(width: 2, height: 46.h, color: RadioColors.needle),
            ),
            if (widget.errorText != null)
              Positioned.fill(
                child: ColoredBox(
                  color: Colors.black54,
                  child: Center(
                    child: TextButton.icon(
                      onPressed: widget.onRetry,
                      icon: const Icon(Icons.refresh, color: RadioColors.label),
                      label: Text(
                        widget.errorText!,
                        style: TextStyle(
                            color: RadioColors.label, fontSize: 13.sp),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _StationCard extends StatelessWidget {
  const _StationCard({
    required this.controller,
    required this.index,
    required this.reciter,
    required this.onTap,
  });

  final PageController controller;
  final int index;
  final Reciter reciter;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        // 0 at the needle, 1 one card away.
        final page = controller.hasClients && controller.position.haveDimensions
            ? controller.page!
            : controller.initialPage.toDouble();
        final d = (page - index).abs().clamp(0.0, 1.0);
        final active = d < 0.5;
        return Transform.scale(
          scale: 1 - 0.12 * d,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: EdgeInsets.all(5.r),
            decoration: BoxDecoration(
              // Figma 26:570 (active) vs 26:566 (idle).
              color: active ? const Color(0x40FFE4BB) : RadioColors.cardIdleBg,
              borderRadius: BorderRadius.circular(active ? 15.r : 18.r),
              border: active
                  ? Border.all(color: RadioColors.cardActiveBorder, width: 2.5)
                  : null,
              boxShadow: active
                  ? const [BoxShadow(color: RadioColors.glow, blurRadius: 31)]
                  : null,
            ),
            child: Opacity(opacity: active ? 1 : 0.75, child: child),
          ),
        );
      },
      child: GestureDetector(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 4.h),
          child: Column(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12.r),
                  child: ReciterPortrait(reciter: reciter),
                ),
              ),
              SizedBox(height: 6.h),
              Text(
                reciter.displayName(context.lang),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: RadioColors.label, fontSize: 11.sp),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Decorative AM scale (522 … 1600 kHz) like the vintage dial.
class _FrequencyScalePainter extends CustomPainter {
  const _FrequencyScalePainter();

  static const _labels = ['522', '700', '900', '1000', '1200', '1400', '1600'];

  @override
  void paint(Canvas canvas, Size size) {
    final tick = Paint()
      ..color = RadioColors.label.withValues(alpha: 0.6)
      ..strokeWidth = 1;
    const count = 60;
    for (var i = 0; i <= count; i++) {
      final x = size.width * i / count;
      final h = i % 10 == 0 ? 12.0 : (i % 5 == 0 ? 8.0 : 4.0);
      canvas.drawLine(Offset(x, 0), Offset(x, h), tick);
    }
    for (var i = 0; i < _labels.length; i++) {
      final tp = TextPainter(
        text: TextSpan(
          text: _labels[i],
          style: const TextStyle(color: RadioColors.label, fontSize: 9),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final x = (size.width - tp.width) * i / (_labels.length - 1);
      tp.paint(canvas, Offset(x, size.height - tp.height - 2));
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _DialArrow extends StatelessWidget {
  const _DialArrow(
      {required this.glyph, required this.label, required this.onTap});

  final String glyph;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          width: 22.w,
          child: Center(
            // LTR so the bidi algorithm doesn't mirror ‹ › in Arabic.
            child: Text(
              glyph,
              textDirection: TextDirection.ltr,
              style: TextStyle(
                  color: RadioColors.arrow, fontSize: 34.sp, height: 1),
            ),
          ),
        ),
      ),
    );
  }
}
