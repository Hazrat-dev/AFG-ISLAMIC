import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/localization/strings.dart';
import '../../shared/widgets/logo.dart';
import 'data.dart';

class QuranScreen extends ConsumerStatefulWidget {
  const QuranScreen({super.key});
  @override
  ConsumerState<QuranScreen> createState() => _QuranState();
}

class _QuranState extends ConsumerState<QuranScreen> {
  String query = '';

  @override
  Widget build(BuildContext context) {
    final lib = ref.watch(libraryProvider);
    return ref.watch(quranProvider).when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text(context.tr('error'))),
          data: (all) => DefaultTabController(
            length: 4,
            child: Column(children: [
              TabBar(isScrollable: true, tabs: [
                for (final k in ['surahs', 'bookmarks', 'favorites', 'history'])
                  Tab(text: context.tr(k)),
              ]),
              Expanded(
                  child: TabBarView(children: [
                _search(all),
                _saved(all, lib.bookmarks),
                _saved(all, lib.favorites),
                _saved(all, lib.history),
              ])),
            ]),
          ),
        );
  }

  Widget _ayah(List<Surah> all, int s, int a, [String? text]) => ListTile(
        title: Text('${all[s - 1].name}  $s:$a'),
        subtitle: text == null
            ? null
            : Text(text, maxLines: 3, overflow: TextOverflow.ellipsis),
        onTap: () => context.push('/surah/$s?ayah=$a'),
      );

  Widget _saved(List<Surah> all, List<String> keys) => keys.isEmpty
      ? Center(child: Text(context.tr('empty')))
      : ListView(children: [
          for (final k in keys)
            _ayah(all, int.parse(k.split(':')[0]), int.parse(k.split(':')[1])),
        ]);

  Widget _search(List<Surah> all) {
    final q = normalize(query.trim());
    final lang = Localizations.localeOf(context).languageCode;
    final rows = <Widget>[];
    final ref = RegExp(r'^(\d+):(\d+)$').firstMatch(q);
    if (ref != null) {
      final s = int.parse(ref[1]!), a = int.parse(ref[2]!);
      if (s >= 1 && s <= 114 && a >= 1 && a <= all[s - 1].verses.length) {
        rows.add(_ayah(all, s, a));
      }
    }
    for (final s in all) {
      if (q.isEmpty ||
          '${s.id}' == q ||
          normalize('${s.name} ${s.latin} ${s.meaning}').contains(q)) {
        rows.add(ListTile(
          leading: Stack(alignment: Alignment.center, children: [
            const Logo(size: 44),
            Text('${s.id}',
                style: const TextStyle(color: Colors.white, fontSize: 11)),
          ]),
          title: Text('${s.name}  ${s.latin}'),
          subtitle: Text('${lang == 'en' ? '${s.meaning}, ' : ''}'
              '${context.tr(s.type)}, ${s.verses.length} ${context.tr('ayahs')}'),
          onTap: () => context.push('/surah/${s.id}'),
        ));
      }
    }
    if (q.length >= 3) {
      var hits = 0;
      for (final s in all) {
        for (var i = 0; i < s.verses.length && hits < 50; i++) {
          final v = s.verses[i];
          final t = v[lang] ?? v['ar']!;
          if (normalize(v['ar']!).contains(q) || normalize(t).contains(q)) {
            rows.add(_ayah(all, s.id, i + 1, t));
            hits++;
          }
        }
      }
    }
    return Column(children: [
      Padding(
        padding: const EdgeInsets.all(12),
        child: TextFormField(
          initialValue: query,
          onChanged: (v) => setState(() => query = v),
          decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search),
              hintText: context.tr('search'),
              border: const OutlineInputBorder()),
        ),
      ),
      Expanded(
          child: ListView.builder(
              itemCount: rows.length, itemBuilder: (_, i) => rows[i])),
    ]);
  }
}
