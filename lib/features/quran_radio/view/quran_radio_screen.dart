import 'package:flutter/material.dart';

import '../../../core/widgets/coming_soon.dart';

/// Tab 3: Egyptian Holy Quran Radio live stream.
/// Placeholder until phase 4 (stream URL must be verified first).
class QuranRadioScreen extends StatelessWidget {
  const QuranRadioScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ComingSoon(
      icon: Icons.cell_tower,
      title: 'إذاعة القرآن الكريم',
      subtitle: 'البث المباشر من القاهرة. قريباً.',
    );
  }
}
