import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// A wooden plank with tapes standing on it. Tapes scroll sideways on
/// narrow screens so the design's 5-per-shelf layout is kept.
class WoodShelf extends StatelessWidget {
  const WoodShelf({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 110.w,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            itemCount: children.length,
            separatorBuilder: (_, __) => SizedBox(width: 14.w),
            itemBuilder: (_, i) => Align(
              alignment: Alignment.bottomCenter,
              child: children[i],
            ),
          ),
        ),
        Container(
          height: 18.h,
          margin: EdgeInsets.symmetric(horizontal: 8.w),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(3.r),
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFC9A06A), Color(0xFF8E6232)],
            ),
            boxShadow: const [
              BoxShadow(color: Colors.black26, blurRadius: 14, offset: Offset(0, 10)),
            ],
          ),
        ),
      ],
    );
  }
}
