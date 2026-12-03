import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../player/cubit/sleep_timer_cubit.dart';
import '../cubit/settings_cubit.dart';

/// Tab 4: language, appearance, audio (sleep timer, Wi-Fi only), about.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final settings = context.watch<SettingsCubit>();
    final s = settings.state;
    return SafeArea(
      bottom: false,
      child: ListView(
        padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 24.h),
        children: [
          Text(l10n.tabSettings,
              style: TextStyle(fontSize: 28.sp, fontWeight: FontWeight.w700)),
          SizedBox(height: AppGap.xxxl.h),
          _Section(
            title: l10n.settingsLanguage,
            child: _Choice<String>(
              value: s.locale.languageCode,
              options: {'ar': l10n.languageArabic, 'en': l10n.languageEnglish},
              onChanged: (code) => settings.setLocale(Locale(code)),
            ),
          ),
          _Section(
            title: l10n.settingsTheme,
            child: _Choice<ThemeMode>(
              value: s.themeMode,
              options: {
                ThemeMode.light: l10n.themeLight,
                ThemeMode.dark: l10n.themeDark,
                ThemeMode.system: l10n.themeSystem,
              },
              onChanged: settings.setThemeMode,
            ),
          ),
          _Section(
            title: l10n.settingsAudio,
            child: Column(
              children: [
                const _SleepTimerTile(),
                const Divider(height: 1),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.wifiOnly),
                  subtitle: Text(l10n.wifiOnlyHint),
                  value: s.wifiOnly,
                  onChanged: settings.setWifiOnly,
                  activeThumbColor: AppColors.liveRed,
                ),
              ],
            ),
          ),
          _Section(
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.info_outline),
              title: Text(l10n.about),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.go('/settings/about'),
            ),
          ),
        ],
      ),
    );
  }
}

/// Card with the Figma stroke (#B3B3B3) and an optional heading.
class _Section extends StatelessWidget {
  const _Section({this.title, required this.child});

  final String? title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: AppGap.xl.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (title != null) ...[
            Text(title!,
                style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.muted)),
            SizedBox(height: AppGap.s.h),
          ],
          DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.l.r),
              border: Border.all(color: AppColors.stroke, width: AppStroke.s),
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(
                  horizontal: AppGap.l.w, vertical: AppGap.s.h),
              child: child,
            ),
          ),
        ],
      ),
    );
  }
}

/// Segmented choice used for language and theme.
class _Choice<T> extends StatelessWidget {
  const _Choice({
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final T value;
  final Map<T, String> options;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: AppGap.s.h),
      child: SegmentedButton<T>(
        segments: [
          for (final e in options.entries)
            ButtonSegment(value: e.key, label: Text(e.value)),
        ],
        selected: {value},
        showSelectedIcon: false,
        onSelectionChanged: (s) => onChanged(s.first),
      ),
    );
  }
}

/// Off / 15 / 30 / 60 minutes, plus the time left while it runs.
class _SleepTimerTile extends StatefulWidget {
  const _SleepTimerTile();

  @override
  State<_SleepTimerTile> createState() => _SleepTimerTileState();
}

class _SleepTimerTileState extends State<_SleepTimerTile> {
  // Refreshes "stops in N min" while visible; the timer itself lives in
  // SleepTimerCubit and keeps running when this tile is gone.
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(const Duration(seconds: 20), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final timer = context.watch<SleepTimerCubit>();
    final left = timer.minutesLeft();
    return Padding(
      padding: EdgeInsets.symmetric(vertical: AppGap.m.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.bedtime_outlined),
              SizedBox(width: AppGap.l.w),
              Expanded(
                child: Text(l10n.sleepTimer, style: TextStyle(fontSize: 16.sp)),
              ),
              if (left != null)
                Text(l10n.sleepRemaining(left),
                    style: TextStyle(fontSize: 12.sp, color: AppColors.liveRed)),
            ],
          ),
          SizedBox(height: AppGap.s.h),
          Wrap(
            spacing: AppGap.s.w,
            children: [
              ChoiceChip(
                label: Text(l10n.sleepOff),
                selected: left == null,
                onSelected: (_) => timer.cancel(),
              ),
              for (final m in SleepTimerCubit.options)
                ChoiceChip(
                  label: Text(l10n.sleepMinutes(m)),
                  // Not "selected" by remaining time: show what was picked.
                  selected: timer.chosenMinutes == m && left != null,
                  onSelected: (_) => timer.start(m),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
