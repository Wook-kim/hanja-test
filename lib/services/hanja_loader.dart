import 'package:flutter/services.dart' show rootBundle;
import 'package:html/parser.dart' as html_parser;

import '../models/hanja.dart';

class HanjaLoader {
  static const String assetPath = 'assets/hanja_7gup_150.html';

  static Future<List<HanjaEntry>> load() async {
    final raw = await rootBundle.loadString(assetPath);
    final doc = html_parser.parse(raw);
    final sections = doc.querySelectorAll('.section');
    final List<HanjaEntry> list = [];
    for (final section in sections) {
      final title = section.querySelector('.section-title')?.text.trim() ?? '';
      final group = _extractGroup(title);
      final cards = section.querySelectorAll('.hanja-card');
      for (final card in cards) {
        final char = card.querySelector('.hanja-char')?.text.trim() ?? '';
        final reading = card.querySelector('.hanja-reading')?.text.trim() ?? '';
        final meaning = card.querySelector('.hanja-meaning')?.text.trim() ?? '';
        if (char.isEmpty) continue;
        list.add(HanjaEntry(
          char: char,
          reading: reading,
          meaning: meaning,
          group: group,
        ));
      }
    }
    return list;
  }

  static String _extractGroup(String sectionTitle) {
    // Expect formats like: "ㄱ (17자)" -> group "ㄱ"
    if (sectionTitle.isEmpty) return '기타';
    final idx = sectionTitle.indexOf(' ');
    if (idx > 0) return sectionTitle.substring(0, idx).trim();
    final paren = sectionTitle.indexOf('(');
    if (paren > 0) return sectionTitle.substring(0, paren).trim();
    return sectionTitle.trim();
  }
}
