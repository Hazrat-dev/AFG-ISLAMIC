import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/services/settings.dart';

class Surah {
  Surah(Map<String, dynamic> j)
      : id = j['id'],
        name = j['name'],
        latin = j['latin'],
        meaning = j['meaning'],
        type = j['type'],
        verses = [
          for (final v in j['verses']) Map<String, String>.from(v as Map)
        ];
  final int id;
  final String name, latin, meaning, type;
  final List<Map<String, String>> verses;
}

final quranProvider = FutureProvider<List<Surah>>((ref) async {
  final raw = await rootBundle.loadString('assets/quran/quran.json');
  return [for (final j in jsonDecode(raw) as List) Surah(j)];
});

/// Removes harakat and unifies alef/yeh/kaf so typed text can match.
String normalize(String s) => s
    .toLowerCase()
    .replaceAll('\u0670', 'ا')
    .replaceAll(RegExp('[\u0610-\u061A\u064B-\u065F\u06D6-\u06ED\u0640]'), '')
    .replaceAll(RegExp('[أإآٱ]'), 'ا')
    .replaceAll(RegExp('[ىی]'), 'ي')
    .replaceAll('ک', 'ك');

class Library {
  const Library(this.bookmarks, this.favorites, this.history, this.fontSize);
  final List<String> bookmarks, favorites, history; // "surah:ayah"
  final double fontSize;
}

class LibraryNotifier extends Notifier<Library> {
  @override
  Library build() {
    final p = ref.read(prefsProvider);
    return Library(
      p.getStringList('bookmarks') ?? [],
      p.getStringList('favorites') ?? [],
      p.getStringList('history') ?? [],
      p.getDouble('fontSize') ?? 28,
    );
  }

  void _save(Library l) {
    final p = ref.read(prefsProvider);
    p.setStringList('bookmarks', l.bookmarks);
    p.setStringList('favorites', l.favorites);
    p.setStringList('history', l.history);
    p.setDouble('fontSize', l.fontSize);
    state = l;
  }

  List<String> _toggle(List<String> list, String k) => list.contains(k)
      ? list.where((e) => e != k).toList()
      : [k, ...list];

  void bookmark(String k) => _save(Library(_toggle(state.bookmarks, k),
      state.favorites, state.history, state.fontSize));

  void favorite(String k) => _save(Library(state.bookmarks,
      _toggle(state.favorites, k), state.history, state.fontSize));

  /// history.first is the last reading position; one entry per surah.
  void visit(int surah, int ayah) {
    final k = '$surah:$ayah';
    if (state.history.isNotEmpty && state.history.first == k) return;
    final rest = state.history.where((e) => !e.startsWith('$surah:'));
    _save(Library(state.bookmarks, state.favorites,
        [k, ...rest].take(20).toList(), state.fontSize));
  }

  void resize(double v) => _save(
      Library(state.bookmarks, state.favorites, state.history, v));
}

final libraryProvider =
    NotifierProvider<LibraryNotifier, Library>(LibraryNotifier.new);
