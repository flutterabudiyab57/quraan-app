import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'brass_knob.dart';
import '../../../l10n/l10n.dart';

/// "اختيار القارئ" knob. Drag sideways to step stations; each station turns
/// the knob a little (cosmetic).
class TuningKnob extends StatefulWidget {
  const TuningKnob({
    super.key,
    required this.index,
    required this.onNext,
    required this.onPrevious,
  });

  final int index;
  final VoidCallback onNext;
  final VoidCallback onPrevious;

  @override
  State<TuningKnob> createState() => _TuningKnobState();
}

class _TuningKnobState extends State<TuningKnob> {
  static const _stepTurns = 1 / 10;
  static const _dragStep = 32.0; // px of drag per station
  double _drag = 0;

  void _onDrag(DragUpdateDetails d) {
    // Dragging right or up = next (matches the LTR dial).
    _drag += d.delta.dx - d.delta.dy;
    while (_drag >= _dragStep) {
      _drag -= _dragStep;
      widget.onNext();
    }
    while (_drag <= -_dragStep) {
      _drag += _dragStep;
      widget.onPrevious();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          label: context.l10n.chooseReciter,
          // Station number; increased/decreasedValue are required with
          // onIncrease/onDecrease (the dial wraps, these are close enough).
          value: '${widget.index + 1}',
          increasedValue: '${widget.index + 2}',
          decreasedValue: '${widget.index}',
          onIncrease: widget.onNext,
          onDecrease: widget.onPrevious,
          child: GestureDetector(
            onPanUpdate: _onDrag,
            onPanEnd: (_) => _drag = 0,
            onTap: widget.onNext,
            child: BrassKnob(
              turns: widget.index * _stepTurns,
              size: 56.r,
            ),
          ),
        ),
        SizedBox(height: 6.h),
        KnobLabel(text: context.l10n.chooseReciter, icon: Icons.podcasts),
      ],
    );
  }
}
