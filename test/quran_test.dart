import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:islamic/features/quran/data.dart';

void main() {
  test('114 surahs, 6236 ayahs, no empty text', () {
    final raw = File('assets/quran/quran.json').readAsStringSync();
    final all = [for (final j in jsonDecode(raw) as List) Surah(j)];
    expect(all.length, 114);
    final verses = all.expand((s) => s.verses).toList();
    expect(verses.length, 6236);
    for (final v in verses) {
      for (final k in ['ar', 'fa', 'ps', 'en']) {
        expect(v[k], isNotEmpty);
      }
    }
  });

  test('search ignores harakat', () {
    expect(normalize('بِسۡمِ'), normalize('بسۡم'));
  });
}
