import 'package:flutter/material.dart';

/// Cassette cover colour per reciter, sampled from the shelf screenshot.
/// TODO: replace with exact Figma values.
const Map<String, Color> kTapeColors = {
  'refaat': Color(0xFFD9534A),
  'shaashaai': Color(0xFF5E8C6A),
  'mustafa_ismail': Color(0xFFE2A93B),
  'husary': Color(0xFF4F6FA8),
  'minshawi': Color(0xFF8A5A8C),
  'shuaisha': Color(0xFF4A78B0),
  'behairy': Color(0xFFA0683E),
  'banna': Color(0xFF4F9A5A),
  'abdulbasit': Color(0xFFCF4D5C),
  'tablawi': Color(0xFF3E7F7A),
};

Color tapeColor(String reciterId) => kTapeColors[reciterId] ?? Colors.grey;
