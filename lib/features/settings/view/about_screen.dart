import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../l10n/l10n.dart';

/// /settings/about: what the app is, the "illustrations are artistic"
/// disclaimer (kept by decision 2026-12-03), sources, and the version.
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final body = TextStyle(fontSize: 14.sp, height: 1.6);
    final muted = TextStyle(fontSize: 12.sp, color: AppColors.muted, height: 1.5);
    return SafeArea(
      bottom: false,
      child: ListView(
        padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 24.h),
        children: [
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: IconButton(
              onPressed: () => context.canPop()
                  ? context.pop()
                  : context.go('/settings'),
              icon: const Icon(Icons.arrow_back),
              tooltip: l10n.back,
            ),
          ),
          Text(l10n.about,
              style: TextStyle(fontSize: 28.sp, fontWeight: FontWeight.w700)),
          SizedBox(height: AppGap.l.h),
          Text(l10n.appName,
              style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w700)),
          SizedBox(height: AppGap.s.h),
          Text(l10n.aboutBody, style: body),
          SizedBox(height: AppGap.xxxl.h),
          Text(l10n.aboutIllustrations, style: muted),
          SizedBox(height: AppGap.s.h),
          Text(l10n.aboutAudioSources, style: muted),
          SizedBox(height: AppGap.xxxl.h),
          FutureBuilder<PackageInfo>(
            future: PackageInfo.fromPlatform(),
            builder: (_, snap) => Text(
              snap.hasData ? l10n.version(snap.data!.version) : '',
              style: muted,
            ),
          ),
        ],
      ),
    );
  }
}
