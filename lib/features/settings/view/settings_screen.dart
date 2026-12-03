import 'package:flutter/material.dart';

import '../../../core/widgets/coming_soon.dart';

/// Tab 4: language, theme, sleep timer, Wi-Fi only, about.
/// Placeholder until phase 5.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ComingSoon(
      icon: Icons.settings,
      title: 'الإعدادات',
      subtitle: 'اللغة، المظهر، مؤقت النوم، والتشغيل على الواي فاي. قريباً.',
    );
  }
}
