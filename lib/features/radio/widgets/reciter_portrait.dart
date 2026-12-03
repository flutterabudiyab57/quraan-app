import 'package:flutter/material.dart';

import '../../catalog/domain/reciter.dart';

/// Reciter image with a safe fallback until the Figma images are exported to
/// `assets/images/reciters/<id>.png`.
class ReciterPortrait extends StatelessWidget {
  const ReciterPortrait({
    super.key,
    required this.reciter,
    this.fit = BoxFit.cover,
    this.background = const Color(0xFFEDE3D3),
  });

  final Reciter reciter;
  final BoxFit fit;

  /// Shown behind the fallback icon (e.g. the tape colour on the shelf).
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      reciter.imageAsset,
      fit: fit,
      errorBuilder: (_, __, ___) => ColoredBox(
        color: background,
        child: const Center(
            child: Icon(Icons.person, color: Colors.black26, size: 40)),
      ),
    );
  }
}
